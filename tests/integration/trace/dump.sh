dd if=/sys/kernel/tracing/trace of=/home/ubuntu/trace.txt status=none
journalctl -k --no-pager -o short-precise > /home/ubuntu/kern.txt
chmod 644 /home/ubuntu/trace.txt /home/ubuntu/kern.txt
python3 /home/ubuntu/pipe-pages.py > /home/ubuntu/pipes.txt 2>&1
chmod 644 /home/ubuntu/pipes.txt
