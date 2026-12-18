#!/usr/bin/bash
  WD=`readlink -f $0`
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`

  function lastVisit {
    docker ps -a > $WD/dockers
    for u in $(basename -a $(ls -d /home/*)); do
      lastb=0
      [ -e /home/$u/$u/.bash_history ] && lastb=`stat -c %Y /home/$u/$u/.bash_history`
      lastw=` sudo tac /home/$u/log/nginx-access.log | grep -avn -m 1 ' - - ' | sed 's/:.*//'`
      lastw=` sudo  tail -n $lastw /home/$u/log/nginx-access.log | grep -av ' - - ' | awk 'END{gsub("\[",""); print $4}' | awk '{gsub("[/:]",FS,$0); print mktime(sprintf("%d %d %d %d %d %d",$3,(((index("JanFebMarAprMayJunJulAugSepOctNovDec",$2)-1)/3)+1),$1,$4,$5,$6) )}'`
      lastr=0
      [ -e /home/$u/$u/.local/share/rstudio/client-state/workbenchp.persistent ] && lastr=`stat -c %Y /home/$u/$u/.local/share/rstudio/client-state/workbenchp.persistent`
      last=$lastb
      [ $last -lt $lastw ] && last=$lastw
      [ $last -lt $lastr ] && last=$lastr
      echo -e "`date +'%Y-%m-%d' --date=@$last`\t`date +'%Y-%m-%d' --date=@$lastb`\t`date +'%Y-%m-%d' --date=@$lastw`\t`date +'%Y-%m-%d' --date=@$lastr`\t$u\t`awk "/$u\$/{print \\$4 \\$5 \"_\" \\$7 \\$8 \\$9}" $WD/dockers`\t`sudo cat /home/$u/setup/installed_packages.txt | tr '\n' ' '`"
    done
  }
  [ ! -d $WD/users ] && mkdir $WD/users
  lastVisit | sort > $WD/users/users_$(date +'%Y-%m-%d').txt
  [ -e $WD/sync_admin.sh ] && $WD/sync_admin.sh
  cat $WD/users/users_$(date +'%Y-%m-%d').txt
