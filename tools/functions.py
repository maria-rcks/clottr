"""Compares the C functions in app/sys.blood with the headers of the system it runs on, and those that
clottr calls in itself with their own definitions.

  functions.py own app                                clottr's own, both sides

  functions.py list app/sys.blood > functions.txt     what clottr declares, one function per line
  functions.py check functions.txt                    on the Mac, with Apple's headers
  functions.py check functions.txt unix               anywhere, only the functions every Unix has

A letter stands for how a value travels: p an address, 1 2 4 8 a whole number of that many bytes, d and f
floating point, v nothing, and from A on a structure, one letter for every 8 bytes. A number where the
header wants an address is a fault, unless app/sys.blood says that it is one."""
import os, re, subprocess, sys, tempfile

# mkdir and creat aren't among them: how large a mode is differs.
UNIX = 'calloc free getpid mmap munmap localtime_r time dlopen _exit sleep memcpy signal setenv getenv write pwrite close'.split()
STRUCTS = {'Rect': 32, 'Spot2': 16, 'HotKeyId': 8}
KINDS = {'f64': 'd', 'f32': 'f', 'bool': '1', 'u8': '1', 'i16': '2', 'u16': '2', 'i32': '4', 'u32': '4', 'i64': '8', 'u64': '8', '': 'v'}

def split(text):
    parts, depth, last = [], 0, ''
    for i, c in enumerate(text):
        if c in '<([': depth += 1
        if c in '>)]' and text[i - 1] != '-': depth -= 1
        if c == ',' and depth == 0: parts.append(last); last = ''
        else: last += c
    return [p.strip() for p in parts + [last] if p.strip()]

def declared(name):
    for line in open(name):
        m = re.match(r'\s*fn \w+\((.*)$', line)
        if not m or ' = "' not in line: continue
        code, _, note = m[1].partition(' // ')
        depth, end = 1, 0
        while depth: depth += {'(': 1, ')': -1}.get(code[end], 0); end += 1
        symbol = re.search(r'= "(\w+)"', code[end:])[1]
        if symbol.startswith('clottr_'): continue
        addresses = note.removeprefix('address:').split() if note.startswith('address:') else []
        back = code[end:].split('=')[0].strip().removeprefix('->').strip()
        shape = 'p' if 'result' in addresses else KINDS.get(back) or (chr(65 + STRUCTS[back] // 8 - 1) if back in STRUCTS else 'p')
        for p in split(code[:end - 1]):
            how, kind = p.split(':', 1); kind = kind.strip(); words = how.split()
            if 'mut' in words or '@ptr' in words or words[-1] in addresses: shape += 'p'
            elif kind in STRUCTS: shape += chr(65 + STRUCTS[kind] // 8 - 1) if 'move' in words else 'p'
            else: shape += KINDS.get(kind, 'p')
        yield symbol, shape

APPLE = ''.join(f'#import <{h}>\n' for h in '''AppKit/AppKit.h Carbon/Carbon.h CoreGraphics/CoreGraphics.h CoreMedia/CoreMedia.h CoreText/CoreText.h
    CoreVideo/CoreVideo.h ImageIO/ImageIO.h IOSurface/IOSurface.h VideoToolbox/VideoToolbox.h sys/sysctl.h sys/stat.h signal.h fcntl.h malloc/malloc.h objc/runtime.h objc/message.h libproc.h'''.split())
EVERY = '#include <stdlib.h>\n#include <stdio.h>\n#include <string.h>\n#include <time.h>\n#include <unistd.h>\n#include <dlfcn.h>\n#include <sys/mman.h>\n#include <sys/stat.h>\n#include <signal.h>\n#include <fcntl.h>\n'
# The two that Apple's headers leave out, as its open source has them.
EXTRA = 'extern "C" void *objc_autoreleasePoolPush(void);\nextern "C" void objc_autoreleasePoolPop(void *);\n'
CODE = '''
template <class T> char kind() {
    if constexpr (__is_void(T)) return 'v';
    else if constexpr (__is_floating_point(T)) return sizeof(T) == 8 ? 'd' : 'f';
    else if constexpr (__is_integral(T) || __is_enum(T)) return '0' + sizeof(T);
    else if constexpr (__is_class(T) || __is_union(T)) return 'A' + (sizeof(T) + 7) / 8 - 1;
    else return 'p';
}
static int bad = 0;
static void compare(const char *name, const char *want, const char *got) {
    // A result nobody reads may be declared as nothing.
    if (!strcmp(want + 1, got + 1) && (want[0] == got[0] || want[0] == 'v')) return;
    printf("FAIL  %s is %s in the header, clottr has %s\\n", name, got, want); bad++;
}
template <class R, class... A> void check(const char *name, const char *want, R (*)(A...)) { char got[] = {kind<R>(), kind<A>()..., 0}; compare(name, want, got); }
template <class R, class... A> void check(const char *name, const char *want, R (*)(A...) noexcept) { char got[] = {kind<R>(), kind<A>()..., 0}; compare(name, want, got); }
int main() {
'''

def compile_and_run(rows, unix):
    lead = EVERY + ('' if unix else APPLE + EXTRA) + CODE
    first = lead.count('\n') + 1
    with tempfile.TemporaryDirectory() as d:
        name = d + ('/f.cpp' if unix else '/f.mm')
        base = ['clang++', '-std=c++17', '-w', '-ferror-limit=0', '-DOS_OBJECT_USE_OBJC=0']
        def write(rows): open(name, 'w').write(lead + ''.join(f'    check("{s}", "{k}", &{s});\n' for s, k in rows) + '    return bad ? 1 : 0;\n}\n')
        write(rows)
        errors = subprocess.run(base + ['-fsyntax-only', name], capture_output=True, text=True).stderr
        gone = {int(n) - first for n in re.findall(r'f\.(?:mm|cpp):(\d+):\d+: error', errors)}
        left = [r for i, r in enumerate(rows) if i not in gone]
        for i in sorted(gone):
            if 0 <= i < len(rows): print(f'      {rows[i][0]} is not in the headers here, so it was not compared')
            else: print(errors[:2000]); return 1
        write(left)
        made = subprocess.run(base + [name, '-o', d + '/f'] + ([] if not unix else ['-ldl']) + (['-Wl,-undefined,dynamic_lookup'] if not unix else []), capture_output=True, text=True)
        if made.returncode: print(made.stderr[:3000]); return 1
        ran = subprocess.run([d + '/f'], capture_output=True, text=True)
        print(ran.stdout, end='')
        print(f'{len(left)} C functions compared with the headers, {ran.stdout.count("FAIL")} wrong')
        return ran.returncode

def own_shape(params, back):
    """What travels, one word for each value. A list is an address and a length, and an address fits in 8 bytes."""
    out = [KINDS.get(back.strip(), back.strip())]
    for p in split(params):
        how, _, kind = p.rpartition(': ') if re.match(r'(@ptr |mut |move )*\w+: ', p) else ('', '', p)
        words, kind = how.split(), kind.strip()
        changed = 'mut' in words or kind.startswith('mut ')
        kind = kind.removeprefix('mut ')
        if kind.startswith('['): out += ['8'] if '@ptr' in words else ['8', '8']
        elif changed or kind in ('Obj', 'Option<Obj>') or 'Ptr<' in kind: out.append('8')
        else: out.append(KINDS.get(kind, kind))
    return ['v' if out[0] in ('()', '') else '8' if out[0] == 'Obj' else out[0]] + out[1:]

def compare_own(folder):
    text = {f: open(os.path.join(folder, f)).read() for f in sorted(os.listdir(folder)) if f.endswith('.blood')}
    made, bad, seen = {}, 0, 0
    signature = r'\((.*)\)\s*(?:->\s*(.*?))?'
    for t in text.values():
        for name, params, back in re.findall(r'@c_fn\("(\w+)"\)\npub fn \w+' + signature + r'\s*\{', t): made[name] = own_shape(params, back)
    for line in text['sys.blood'].split('\n'):
        call = re.match(r'\s*fn \w+' + signature + r'\s*= "(clottr_\w+)"', line)
        kept = re.match(r'\s*@c_symbol\("(clottr_\w+)"\).*CFn<fn\((.*)\) -> (.*)>\s*$', line)
        if not call and not kept: continue
        name, shape = (call[3], own_shape(call[1], call[2] or '')) if call else (kept[1], own_shape(kept[2], kept[3] or ''))
        seen += 1
        if made.get(name) != shape: print(f'FAIL  {name} is {" ".join(made.get(name, ["nowhere"]))}, app/sys.blood has {" ".join(shape)}'); bad += 1
    print(f"{seen} declarations of clottr's own functions compared, {bad} wrong")
    return bad

if sys.argv[1] == 'own': sys.exit(1 if compare_own(sys.argv[2]) else 0)
if sys.argv[1] == 'list':
    for symbol, shape in sorted(set(declared(sys.argv[2]))): print(symbol, shape)
else:
    unix = sys.argv[3:] == ['unix']
    rows = [tuple(l.split()) for l in open(sys.argv[2])]
    sys.exit(compile_and_run([r for r in rows if not unix or r[0] in UNIX], unix))
