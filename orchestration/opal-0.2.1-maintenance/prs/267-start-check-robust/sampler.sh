# Every 5 s: time, used and available MB, top 3 processes by RSS (MB) with command.
free -m | head -2
while true; do
  printf "%s %s | %s\n" "$(date +%T)" "$(free -m | awk '/Mem/{print "used", $3, "avail", $7}')" \
    "$(ps -eo rss=,args= --sort=-rss | head -3 | awk '{printf "%d MB %s %s %s %s; ", $1/1024, $2, $3, $4, $5}')"
  sleep 5
done
