#!/usr/bin/env python3
"""Read-only repository and mocked launcher checks; no AWS commands are run."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import subprocess
import tempfile
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[1]
BASE = 'https://byui-cloud.github.io/cyber-201-materials/aws-terraform/'
LAUNCHERS = {
    'build.sh': ('mainubuntu.tf', '2\nx'),
    'build201.sh': ('mainbastionjuiceboxeast.tf', 'x'),
    'buildwest.sh': ('mainbastionjuiceboxwest.tf', 'x'),
    'scripts/addons/addvm.sh': ('ubuntu.tf', '2\nx'),
    'scripts/addons/addwestvm.sh': ('ubuntuwest.tf', '1\nx'),
}


def static_checks(live):
    errors = []
    targets = set()
    for script in sorted(ROOT.rglob('*.sh')):
        p = subprocess.run(['/bin/bash', '-n', str(script)], capture_output=True, text=True)
        if p.returncode:
            errors.append(f'{script.name}: {p.stderr.strip()}')
        for line in script.read_text().splitlines():
            if not line.lstrip().startswith('#'):
                targets.update(re.findall(re.escape(BASE) + r'([a-zA-Z0-9_./-]+\.(?:sh|tf))\b', line))
    expected_top = {'build.sh', 'build201.sh', 'buildwest.sh'}
    actual_top = {path.name for path in ROOT.iterdir() if path.is_file()}
    if actual_top != expected_top:
        errors.append(f'Unexpected top-level file layout: {sorted(actual_top)}')
    # Build launchers also construct download URLs from their base variable.
    for script in sorted(ROOT.glob('build*.sh')):
        targets.update(re.findall(r'\$base/([a-zA-Z0-9_./-]+\.(?:sh|tf))\b',
                                  script.read_text()))
    targets.update(('scripts/maintenance/fixnat.sh', 'scripts/maintenance/removenat.sh'))
    for target in sorted(targets):
        if not (ROOT / target).is_file():
            errors.append(f'Missing repository target: {target}')
    if live:
        def check(target):
            try:
                with urlopen(BASE + target, timeout=12) as response:
                    if response.status != 200 or not response.read(1):
                        return f'Empty or unsuccessful Pages response: {target}'
            except OSError as err:
                return f'Could not check {target}: {err}'
            return None

        with ThreadPoolExecutor(max_workers=5) as pool:
            errors.extend(err for err in pool.map(check, sorted(targets)) if err)
    print(f'Checked {len(list(ROOT.rglob("*.sh")))} shell files and {len(targets)} distinct public download targets.')
    return errors


def simulated_failure(script, target, data, phase):
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        bin_dir = work / 'bin'
        bin_dir.mkdir()
        if Path(script).name.startswith('add'):
            (work / 'byuieast').mkdir()
            region = 'west' if Path(script).name == 'addwestvm.sh' else 'east'
            (work / 'byuieast' / f'mainbastionjuicebox{region}.tf').touch()
        stub = bin_dir / 'stub'
        stub.write_text(r'''#!/bin/bash
name=${0##*/}
case "$name" in
  curl)
    out=''
    while (( $# > 1 )); do
      if [[ $1 == -o ]]; then out=$2; shift; fi
      shift
    done
    asset=${!#}
    asset=${asset##*/}
    if [[ $MOCK_PHASE == download && $asset == "$MOCK_TARGET" ]]; then
      printf 'download_failed\n' >> "$MOCK_LOG"
      exit 22
    fi
    case "$asset" in
      *.sh) printf '#!/bin/bash\nprintf "runner\\n" >> "$MOCK_LOG"\n' > "${out:-$asset}" ;;
      *.tf) echo "# mock template" > "${out:-$asset}" ;;
    esac
    ;;
  terraform)
    if [[ $1 == -chdir=* ]]; then shift; fi
    printf '%s\n' "$1" >> "$MOCK_LOG"
    if [[ $MOCK_PHASE == "$1" ]]; then
      exit 42
    fi
    ;;
  sudo) ;;
  aws|ssh|scp|wget) printf 'unexpected_command\n' >> "$MOCK_LOG"; exit 99 ;;
esac
''')
        stub.chmod(0o755)
        for name in ('curl', 'terraform', 'sudo', 'aws', 'ssh', 'scp', 'wget'):
            (bin_dir / name).symlink_to(stub)
        log = work / 'events'
        log.touch()
        env = {
            'HOME': temp, 'PATH': os.pathsep.join((str(bin_dir), '/usr/bin', '/bin')),
            'MOCK_PHASE': phase, 'MOCK_TARGET': target, 'MOCK_LOG': str(log),
        }
        done = subprocess.run(['/bin/bash', str(ROOT / script)], input=data, text=True,
                              cwd=work, env=env, capture_output=True, timeout=10)
        events = log.read_text().splitlines()
        injected = ('download_failed' if phase == 'download' else phase) in events
        continued = 'runner' in events or (phase != 'apply' and 'apply' in events)
        if not injected or continued or done.returncode == 0 or 'unexpected_command' in events:
            return f'{script}: {phase} failure did not stop cleanly (exit {done.returncode}; events: {", ".join(events)})'
        return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--live', action='store_true', help='Also fetch the public download URLs.')
    parser.add_argument('--launcher-errors', action='store_true', help='Run mocked failure cases.')
    opts = parser.parse_args()
    errors = static_checks(opts.live)
    if opts.launcher_errors:
        for script, (target, data) in LAUNCHERS.items():
            phases = ('download', 'init', 'plan', 'apply') if script.startswith('build') else ('download', 'apply')
            for phase in phases:
                if error := simulated_failure(script, target, data, phase):
                    errors.append(error)
    for error in errors:
        print(f'FAIL: {error}')
    return bool(errors)


if __name__ == '__main__':
    raise SystemExit(main())
