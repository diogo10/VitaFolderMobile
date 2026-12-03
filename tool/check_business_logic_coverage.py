"""Enforces coverage for the workspace's business and data layers.

Domain and application layers must stay at 100% line coverage per file under
lib/**/domain/, lib/**/application/, packages/*/lib/**/domain/, or
packages/*/lib/**/application/. Data-layer files (lib/**/data/ and
packages/*/lib/**/data/) are reported per file and must keep their aggregate
line coverage at or above DATA_COVERAGE_BASELINE. The baseline is a ratchet:
raise it when data coverage improves, never lower it to let a regression
through.

Reads coverage/lcov.info (written by `flutter test --coverage`) and fails when
a domain/application file drops below 100% or the data aggregate drops below
the baseline. Extracted from the inline CI script so it can also run locally:
`python3 tool/check_business_logic_coverage.py`.

Melos workspace: aggregates the root `coverage/lcov.info` plus every
`packages/*/coverage/lcov.info` (each package resolves its own `lib/`
paths, so entries are namespaced per package before merging).
"""
import glob
import sys

LCOV_ROOT = 'coverage/lcov.info'
LCOV_PACKAGES = 'packages/*/coverage/lcov.info'

# Measured workspace data-layer coverage at introduction: 85.33% (378/443).
# Keep a small margin so floating-point rounding never flakes CI, while any
# real regression in a data repository or model still fails the gate.
DATA_COVERAGE_BASELINE = 85.0


def parse_lcov(path, namespace):
    files = {}
    current = None
    try:
        with open(path) as f:
            for raw in f:
                line = raw.strip()
                if line.startswith('SF:'):
                    current = f'{namespace}:{line[3:]}'
                    files.setdefault(current, [0, 0])
                elif line.startswith('DA:') and current is not None:
                    parts = line[3:].split(',')
                    if len(parts) >= 2:
                        files[current][1] += 1
                        try:
                            if int(parts[1]) > 0:
                                files[current][0] += 1
                        except ValueError:
                            pass
                elif line == 'end_of_record':
                    current = None
    except FileNotFoundError:
        print(f'::warning::Coverage file not found (skipped): {path}')
    return files


def lcov_candidates():
    found = []
    try:
        with open(LCOV_ROOT):
            found.append((LCOV_ROOT, 'app'))
    except FileNotFoundError:
        pass
    for path in sorted(glob.glob(LCOV_PACKAGES)):
        namespace = path.split('/')[1]
        found.append((path, namespace))
    return found


def is_business_logic(path):
    # Layer convention: application/ holds use cases/services,
    # domain/ holds entities/repositories/usecases.
    return '/domain/' in path or '/application/' in path


def is_data_layer(path):
    # Repositories and models talking to Supabase/first-party stores.
    return '/data/' in path


def percentage(hit, found):
    return 100.0 * hit / found if found else 100.0


def report_layer(files):
    """Print one line per file and return (hit, found)."""
    total_hit = 0
    total_found = 0
    for path in sorted(files):
        hit, found = files[path]
        total_hit += hit
        total_found += found
        print(f'{percentage(hit, found):6.2f}% ({hit}/{found}) {path}')
    return total_hit, total_found


def main():
    candidates = lcov_candidates()
    if not candidates:
        print('::error::No coverage files found (root or packages).')
        sys.exit(1)
    files: dict[str, list[int]] = {}
    for path, namespace in candidates:
        for key, value in parse_lcov(path, namespace).items():
            files.setdefault(key, [0, 0])
            files[key][0] += value[0]
            files[key][1] += value[1]
    business = {k: v for k, v in files.items() if is_business_logic(k)}
    data = {k: v for k, v in files.items() if is_data_layer(k)}

    if not business:
        print('::error::No business-logic files found in coverage.')
        sys.exit(1)
    if not data:
        print('::error::No data-layer files found in coverage.')
        sys.exit(1)

    failures = []

    print('Business logic (domain/ + application/):')
    business_hit, business_found = report_layer(business)
    for path in sorted(business):
        hit, found = business[path]
        if percentage(hit, found) < 100.0:
            failures.append(path)

    print('Data layer (data/):')
    data_hit, data_found = report_layer(data)

    business_pct = percentage(business_hit, business_found)
    data_pct = percentage(data_hit, data_found)
    print(
        f'TOTAL business logic: {business_pct:.2f}% '
        f'({business_hit}/{business_found})'
    )
    print(
        f'TOTAL data layer: {data_pct:.2f}% ({data_hit}/{data_found}) '
        f'(baseline {DATA_COVERAGE_BASELINE:.2f}%)'
    )

    if failures:
        print('::error::Business-logic coverage below 100% for:')
        for path in failures:
            print(f'::error:: - {path}')

    data_regressed = data_pct < DATA_COVERAGE_BASELINE
    if data_regressed:
        print(
            '::error::Data-layer coverage dropped below the enforced '
            f'baseline of {DATA_COVERAGE_BASELINE:.2f}%: '
            f'{data_pct:.2f}% ({data_hit}/{data_found})'
        )

    if failures or data_regressed:
        sys.exit(1)

    print('Business-logic coverage is 100% and the data layer meets its baseline.')


if __name__ == '__main__':
    main()
