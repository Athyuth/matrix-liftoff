#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#include <mach/mach.h>
static int gpuLoad(void) {
  io_service_t svc =
      IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AGXAccelerator"));
  if (!svc)
    return -1;
  NSDictionary *p = CFBridgingRelease(
      IORegistryEntryCreateCFProperty(svc, CFSTR("PerformanceStatistics"), kCFAllocatorDefault, 0));
  IOObjectRelease(svc);
  NSNumber *v = p[@"Device Utilization %"];
  return v ? v.intValue : -1;
}
static int cpuLoad(void) {
  static host_cpu_load_info_data_t prev;
  static mach_port_t port;
  if (!port)
    port = mach_host_self();
  host_cpu_load_info_data_t info;
  mach_msg_type_number_t count = HOST_CPU_LOAD_INFO_COUNT;
  if (host_statistics(port, HOST_CPU_LOAD_INFO, (host_info_t)&info, &count) != KERN_SUCCESS)
    return -1;
  unsigned total = 0;
  for (int i = 0; i < CPU_STATE_MAX; i++)
    total += info.cpu_ticks[i] - prev.cpu_ticks[i];
  unsigned idle = info.cpu_ticks[CPU_STATE_IDLE] - prev.cpu_ticks[CPU_STATE_IDLE];
  prev = info;
  return total ? (100. - 100. * idle / total) : -1;
}
