#!/bin/bash
set -e

# Path config
ROOT=/Users/jiaxi/.gemini/antigravity/scratch/hurd/xnu-hurd
COMPAT=$ROOT/compat
HURD=$ROOT/hurd

# Flags
CFLAGS="-I$COMPAT -I$HURD -I$HURD/include -I/tmp/rumprun/src-netbsd/sys/rump/include -D_MACH_USER_ -D_GNU_SOURCE"
LDFLAGS="-L$COMPAT -L$ROOT/lib -lpthread"

echo "1. Checking dependencies..."
if [ ! -f "$COMPAT/libports_xnu.a" ]; then
    echo "Error: libports_xnu.a not found. Please build it first."
    exit 1
fi

echo "2. Compiling rumpuser_xnu (mach-o)..."
gcc $CFLAGS -c $COMPAT/rumpuser_xnu.c -o rumpuser.o

echo "3. Compiling block-rump.c (with shim)..."
# We need to stub libmachdev for now to compile block-rump
cat > machdev_stub.c << 'EOC'
#include <mach/mach.h>
#include <device/device.h>
struct machdev_device_emulation_ops { void *ops; };
void machdev_register(struct machdev_device_emulation_ops *ops) {}
kern_return_t machdev_create_device_port(int size, void **bd) { *bd = malloc(size); return 0; }
EOC

gcc $CFLAGS -c machdev_stub.c -o machdev_stub.o
gcc $CFLAGS -c block-rump.c -o block-rump.o

echo "4. Linking..."
gcc -o rumpdisk_xnu \
    block-rump.o rumpuser.o machdev_stub.o \
    $COMPAT/libports_xnu.a \
    $LDFLAGS \
    -lpthread

echo "Done! ./rumpdisk_xnu created"
ls -lh rumpdisk_xnu
