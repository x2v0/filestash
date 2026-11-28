import io, sys
p = sys.argv[1] if len(sys.argv) > 1 else 'CMakeLists.txt'
src = io.open(p, encoding='utf-8').read()
marker = 'if(FALSE) # Termux: skip NDK cpufeatures'
if marker in src:
    print('[=] already patched:', p)
else:
    if 'if(ANDROID)' not in src:
        print('[-] if(ANDROID) not found in', p)
        sys.exit(1)
    src = src.replace('if(ANDROID)', marker, 1)
    io.open(p, 'w', encoding='utf-8').write(src)
    print('[+] patched:', p)
