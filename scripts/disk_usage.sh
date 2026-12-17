#!/usr/bin/bash
  WD=`readlink -f $0` # bash -e ./disk_usage.sh
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  echo $WD
  exit
  df -h | grep ^/dev/ | tee $WD/disk_usage.txt
  sudo repquota -as | awk '!($3~/K$/) && (NR>5) {print $3 "\t" $1}' | sort -hr | tee -a $WD/disk_usage.txt
  docker images | tee -a $WD/disk_usage.txt
  echo "
  
  Used inside Docker images:" | tee -a $WD/disk_usage.txt
  docker ps -a --format '{{.Size}}  {{.Names}}' | sort -hr | tee -a $WD/disk_usage.txt

  function lastVisit {
    docker ps -a > $WD/dockers
    for u in $(basename -a $(ls -d /home/*)); do
      lastb=0
      [ -e /home/$u/$u/.bash_history ] && lastb=`stat -c %Y /home/$u/$u/.bash_history`
      lastw=0
      [ $(sudo grep -c -v ' - - ' /home/$u/log/nginx-access.log) -gt 0 ] && lastw=`sudo grep -av ' - - ' /home/$u/log/nginx-access.log | awk 'END{gsub("\[",""); print $4}' | awk '{gsub("[/:]",FS,$0); print mktime(sprintf("%d %d %d %d %d %d",$3,(((index("JanFebMarAprMayJunJulAugSepOctNovDec",$2)-1)/3)+1),$1,$4,$5,$6) )}'`
      last=$lastb
      [ $lastb -lt $lastw ] && last=$lastw
      echo -e "`date +'%Y-%m-%d' --date=@$last`\t`date +'%Y-%m-%d' --date=@$lastb`\t`date +'%Y-%m-%d' --date=@$lastw`\t$u\t`awk "/$u\$/{print \\$4 \\$5 \"_\" \\$7 \\$8 \\$9}" dockers`\t`sudo cat /home/$u/setup/installed_packages.txt | tr '\n' ' '`"
    done
  }
  docker ps -a  --format '{{.Names}}' > $WD/dockers && awk '!/^#/ {print $2}' $WD/staff.tsv | grep -v -f $WD/dockers
  [ ! -d $WD/users ] && mkdir $WD/users
  lastVisit | sort > $WD/users/users_$(date +'%Y-%m-%d').txt
  cat $WD/users/users_$(date +'%Y-%m-%d').txt
