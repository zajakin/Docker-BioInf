#!/usr/bin/bash
  nuser=$1
  [ "$nuser" = "" ] && echo "Usage: recreate_docker_image.sh <user name>" && exit

  echo $nuser
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  SD=$WD
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  docker exec $nuser bash -c "apt-mark showmanual | grep -vFf /image_packages.txt > /etc/supervisor/conf.d/installed_packages.txt"
  docker stop $nuser
  sudo kill -9 ` docker inspect -f '{{.State.Pid}}' $nuser`
  sudo kill -9 ` sudo ps aux | grep containerd-shim | grep $(docker inspect -f '{{.Id}}' $nuser) | awk '{print $2}'`
  docker stop $nuser
  docker rm $nuser

  [ "$nuser" != "" ] && $SD/add_user.sh $nuser
  [ "$nuser" != "" ] && $SD/remove_not_used_docker_images.sh
