"""python3 regression.py /nix/store/...-find-no-remote — no real mounts needed."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile


def suite(pkg, tmp):
    mount = tmp / 'A/Waytech/123pan'
    local = tmp / 'A/Waytech/CloudDrive2'
    for p in [mount / 'sub', local, tmp / 'B/123pan', tmp / 'out', tmp / 'bin',
              tmp / 'Waytech/123pan', tmp / ',', tmp / '-x', tmp / '!', tmp / '(']:
        p.mkdir(parents=True)
    for p in [mount / 'remote', mount / 'sub/item.txt', local / 'local',
              tmp / 'B/123pan/local', tmp / 'Waytech/123pan/local', tmp / '-exec',
              tmp / '-delete']:
        p.touch()
    for name, target in [('alias', mount), ('rootlink', tmp / 'A'),
                         ('out/remote-link', mount), ('out/parent', mount.parent),
                         ('out/local-link', local)]:
        (tmp / name).symlink_to(target)
    env = dict(os.environ, LC_ALL='C', PATH=f"{tmp}/bin:{os.environ['PATH']}")
    table = tmp / 'mounts'
    mock = tmp / 'bin/findmnt'
    mock.write_text(f'#!/bin/sh\nexec cat "{table}"\n')
    mock.chmod(0o755)

    def mounts(*paths):
        def raw(p):
            return ''.join(chr(b) if 33 <= b < 127 and b != 92 else f'\\x{b:02x}'
                           for b in os.fsencode(p))
        table.write_text(''.join(f'{raw(p)} fuse.test\n' for p in paths))

    count = 0

    def check(tool, *args, rc=0, out='', cwd=tmp, stdin=b''):
        nonlocal count
        cp = subprocess.run([pkg / 'bin' / tool, *args], cwd=cwd, input=stdin,
                            capture_output=True, env=env, timeout=4)
        assert cp.returncode == rc and (out is None or cp.stdout == os.fsencode(out)), (
            cwd, tool, args, cp.returncode, cp.stdout, cp.stderr, rc, out)
        count += 1

    def f(*args, **kw):
        check('find', *args, **kw)

    def g(*args, **kw):
        check('fd', *args, **kw)

    mounts(mount)
    for p in ['A', 'A/', 'A//', 'A/.', 'out/../A', str(tmp / 'A')]:
        f(p, '-maxdepth', '3', '-name', 'remote')
        g('-d3', 'remote', p)
    f('.', '-maxdepth', '3', '-name', 'remote', cwd=tmp / 'A')
    f('/', '-maxdepth', '0', '-printf', '%p', out='/')
    for prefix in [('--',), ('-O02',), ('-O12',), ('-D', 'rates')]:
        f(*prefix, '../A', '-maxdepth', '3', '-name', 'remote', cwd=tmp / 'out')
    for prefix in ['-D', '-Dtree', '-Oinvalid']:
        f(prefix, rc=1)
    for path in [',', './-x', './!', './(']:
        f(path, '-maxdepth', '0', out=path+'\n')
    f('A', ',', '-maxdepth', '0', out='A\n,\n')
    for op in ['-depth', '-delete']:
        f('A', '-maxdepth', '3', op, rc=2)
    assert (mount / 'remote').exists()
    f('A', '-depth', '-maxdepth', '0', out='A\n')
    f('A', '-depth', '-maxdepth', '1', '-name', 'Waytech', out='A/Waytech\n')
    for depth in ['2', '02', '0']:
        f('A', '-mindepth', depth, '-maxdepth', '3', '-name', 'remote')
    for depth in ['3', '08', '000000000000000000000003']:
        f('A', '-mindepth', depth, '-maxdepth', '3', rc=2)
    for depth in ['junk', '+3', '1+2']:
        f('A', '-mindepth', depth, '-maxdepth', '3', rc=1)
    f('A', '-mindepth', '8', '-mindepth', '0', '-maxdepth', '3', '-name', 'remote')
    for operand in ['-depth', '-delete']:
        f('A', '-maxdepth', '3', '-name', operand)
    f('A', '-maxdepth', '3', '-name', 'local', '-printf', '%f -delete\\n', out='local -delete\n')
    f('A', '-maxdepth', '3', '-name', 'local', '-exec', 'echo', '+', '-depth', ';', out='+ -depth\n')
    f('A', '-maxdepth', '3', '-name', 'local', '-exec', 'printf', '%s\\n', '{}', '+', out='A/Waytech/CloudDrive2/local\n')
    f('A', '-maxdepth', '3', '-false', '-newermm', '-delete')
    f('A', '-maxdepth', '3', '-false', '-fprintf', 'log', '-delete')
    f('A', '-maxdepth', '3', '-false', '-fprintf', 'log', '-exec', '-o', '-depth', rc=2)
    f('A', '-maxdepth', '3', '-regextype', 'posix-extended', '-regex', '.*remote')
    f('-files0-from', '-', '-maxdepth', '3', cwd=tmp / 'out', stdin=b'../A\0', rc=2)
    f('-L', '-P', 'A', '-maxdepth', '3', '-name', 'remote')
    f('-P', 'rootlink', '-maxdepth', '3', '-depth', out='rootlink\n')
    f('-H', 'rootlink', '-maxdepth', '3', '-name', 'remote')
    f('-H', 'alias', '-maxdepth', '1', rc=2)
    f('-L', 'out', '-maxdepth', '3', '-name', 'remote')
    f('out', '-follow', '-maxdepth', '3', '-name', 'remote')
    f('-L', 'out/local-link', '-maxdepth', '1', '-name', 'local', out='out/local-link/local\n')
    f('-L', 'out', '-maxdepth', '3', '-name', 'local-link', '-printf', '%f', out='local-link')
    f('-L', 'A', '-maxdepth', '3', '-name', 'remote', rc=2)
    # Destructive action only in the TEMPORARY opted-in subtree.
    (mount / 'disposable').touch()
    f(str(mount), '-maxdepth', '1', '-name', 'disposable', '-delete')
    assert not (mount / 'disposable').exists()

    g('-d3', '--and', 'remote', 'remote', cwd=tmp / 'A')
    for opts in [('-C=A',), ('-CA',), ('-C', 'B', '-C', 'A'),
                 ('--strip-cwd-prefix', '-C', 'A'), ('--strip-cwd-prefix=never', '-C', 'A'),
                 ('--hyperlink=never', '--base-directory=A')]:
        g('-d3', *opts, 'remote')
    for opts in [('-1',), ('-tf',), ('-Edir',), ('--max-results=1',), ('--type=f',), ('--',)]:
        g('-d3', *opts, 'local', 'A', out='A/Waytech/CloudDrive2/local\n')
    g('-d3', '-e', 'txt', 'item', str(mount), out=str(mount / 'sub/item.txt')+'\n')
    g('--exact-depth', '3', 'remote', 'A')
    for opt in ['--changed-after', '--newer', '--change-newer-than', '--older', '--change-older-than']:
        g('-d3', opt, '2020-01-01', 'remote', 'A')
    for cmd in ['-x', '-Hx', '--exec', '-X', '--exec-batch']:
        g('-d3', 'remote', cmd, 'printf', '%s\\n', '{}', ';', '../A', cwd=tmp / 'out')
    for cmd in ['-xecho', '-x=echo', '--exec=echo', '-Hxecho', '-Xecho', '--exec-batch=echo']:
        g('-d3', cmd, 'remote', '../A', cwd=tmp / 'out')
        g('-d3', cmd, 'local', '../A', cwd=tmp / 'out', out='../A/Waytech/CloudDrive2/local\n')
    g('--max-buffer-time', '50', '-d3', 'remote', 'A')
    g('-d3', 'local', 'A', '-x', 'echo', 'B', '{}', out='B A/Waytech/CloudDrive2/local\n')
    for roots in [('A', 'B'), ('B', 'A'), ('A', 'Waytech')]:
        g('-d3', 'remote', *roots, rc=2)
    g('-d3', '--search-path', 'B', '--search-path=A', 'remote', rc=2)
    g('-d3', '--search-path=A', 'remote', 'B', rc=2)
    g('-d3', '--search-path=A', 'remote')
    g('-d3', '-L', 'remote', 'out', rc=2)
    g('-d3', '-L', '--no-follow', 'remote', 'A')
    g('-d1', 'remote', 'alias', rc=2)
    g('-d2', '--unknown-future-option', 'remote', 'A', rc=2)
    for opt in ['--exact', '-u', '--no-require-git', '--no-global-ignore-file']:
        g('-d2', opt, 'local', 'B', out='B/123pan/local\n')
    g('-d3', '-q', 'absent', 'A', rc=1)
    g('-d3', 'local', 'A', '-x', 'false', rc=1)

    for name in ['[x]', 'a]b', 'a\\b', 'a{b,c}', 'a*b?', 'one two', 'x\ty',
                 'x\ry', 'ö', 'end\n', 'x\\x20']:
        p = tmp / 'weird' / name
        p.mkdir(parents=True); (p/'marker').touch(); mounts(p)
        f('weird', '-maxdepth', '2', '-name', 'marker')
        g('-d2', 'marker', 'weird')
        f('weird', 'weird/'+name, '-maxdepth', '2', '-name', 'marker', rc=2)
        (p/'marker').unlink(); p.rmdir()
    mounts(mount, mount/'sub')
    f(str(mount), '-maxdepth', '2', '-name', 'item.txt', out=str(mount/'sub/item.txt')+'\n')
    g('-d2', 'item', str(mount), out=str(mount/'sub/item.txt')+'\n')
    for text in ['only-one-column\n', 'relative fuse\n']:
        table.write_text(text); f('A', '-maxdepth', '0', rc=2); g('-d1', '.', 'A', rc=2)
    table.write_text('\n'); f('A', '-maxdepth', '3', '-name', 'remote', out='A/Waytech/123pan/remote\n')
    mounts(mount)
    fail = tmp/'bin/realpath'; fail.write_text('#!/bin/sh\nexit 1\n'); fail.chmod(0o755)
    f('A', '-maxdepth', '3', rc=2); g('-d3', 'remote', 'A', rc=2); fail.unlink()
    mock.write_text('#!/bin/sh\nexit 1\n')
    f('A', '-maxdepth', '3', rc=2); g('-d3', 'remote', 'A', rc=2)
    return count


if __name__ == '__main__':
    with tempfile.TemporaryDirectory(prefix='guard-regression-', dir='/tmp') as d:
        print(f'{suite(Path(sys.argv[1]).resolve(), Path(d))} regression cases passed')
