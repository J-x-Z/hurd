#include <mach/mach.h>
#include <device/device.h>
struct machdev_device_emulation_ops { void *ops; };
void machdev_register(struct machdev_device_emulation_ops *ops) {}
kern_return_t machdev_create_device_port(int size, void **bd) { *bd = malloc(size); return 0; }
