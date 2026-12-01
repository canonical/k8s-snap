cd /sys/kernel/tracing
echo 0 > tracing_on; echo > trace; echo 32768 > buffer_size_kb
echo 'r:aacapret apparmor_capable ret=$retval:s32' >> kprobe_events
echo 'p:aacap apparmor_capable cap=%dx:s32 opts=%cx:u32' >> kprobe_events
echo 'cap == 24 || cap == 21' > events/kprobes/aacap/filter
echo 'ret != 0' > events/kprobes/aacapret/filter
echo stacktrace > events/kprobes/aacapret/trigger
echo 1 > options/userstacktrace; echo 1 > options/sym-userobj
echo 1 > events/kprobes/aacap/enable; echo 1 > events/kprobes/aacapret/enable
echo 1 > events/sched/sched_process_exec/enable; echo 1 > events/sched/sched_process_exit/enable
echo 1 > tracing_on
