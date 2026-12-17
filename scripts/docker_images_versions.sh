#!/usr/bin/bash
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  echo "Old versions of Docker images"
  docker ps -a | sed 's/".*"/CMD/g' > $WD/dockers && docker images -a --filter "dangling=true" -q | xargs -i grep "  {}  " $WD/dockers | awk '{print $4 " " $5 " " $6 "\t" $7 " " $8 " " $9 "\t" $2 "\t" $NF}'
  echo "
  
  Actual versions"
  docker ps -a | sed 's/".*"/CMD/g' > $WD/dockers && docker images -a --format '{{.Repository}} {{.Tag}}' | awk '!/<none>/{print $1}' | xargs -i grep "{}" $WD/dockers | awk '{print $4 " " $5 " " $6 "\t" $7 " " $8 " " $9 "\t" $2 "\t" $NF}'
