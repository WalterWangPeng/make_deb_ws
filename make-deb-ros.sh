#!/bin/sh

version=1.0
rosversion=noetic
save_path=/userdata/lds_mower


if [ ! -z "$3" ]; then
    head_char=`echo $3 | cut -c 1`
    case "$head_char" in
        [0-9])
        version=$3
        ;;
        *)
        echo "error: version number does not start with digit."
        echo "exit."
        exit 1
        ;;
    esac
fi

if [ "" = "$1" ]; then
    echo "输入需要打包目录."
    echo "$0 [打包目录] [打包名称] <版本> <信息描述>"
    exit 1
fi
data=$1
echo "打包目录：$data."

#默认名称
name=ctinav
if [ ! -z "$2" ]; then
    name=$2
fi
echo "打包名称：$name."

for i in `seq 1 ${#name}`;do
   a=`echo $name|cut -c $i`
   case "$a" in
       .|+|/|_)
       echo "错误"
       echo "打包名称不允许带‘$a’字符"
       exit 1
       ;;
   esac  
done

if [ -f "$data/setup.bash" ]; then
    echo "打包的目录文件为工程目录文件，不是节点包文件，是否继续?[Y/N]"
    read answer
    case "$answer" in
        y|Y|yes|YES)
            echo "ok."
        ;;
        n|N|no|NO)
            echo "exit."
            exit 1
        ;;
        *)
            echo "i don't know."
            exit 1
        ;;
    esac
fi

time=$(/userdata/shell/bin/date "+%Y%m%d%H%M" | cut -c 3-)
arch_system=$(dpkg --print-architecture)
current_path=$PWD

echo "生成路径目录."
mkdir -p $current_path/$name$save_path

debiandir=$current_path/DEBIAN
if [ ! -d "$debiandir" ]; then
    mkdir -p $debiandir
    touch $debiandir/changelog
    chmod 664 $debiandir/changelog
    touch $debiandir/control
    chmod 775 $debiandir/control
    touch $debiandir/postinst
    chmod 775 $debiandir/postinst
    touch $debiandir/postrm
    chmod 775 $debiandir/postrm
    
    echo "配置相关参数."
    echo "$name ($(lsb_release -sd)) $(lsb_release -sc); urgency=medium" >> $debiandir/changelog
    echo "" >> $debiandir/changelog
    echo "  * No ev dep (maybe bad): make deb pack.$4" >> $debiandir/changelog
    echo "" >> $debiandir/changelog
    echo " -- cti <iam@cti.org>  $(/userdata/shell/bin/date)" >> $debiandir/changelog

    echo "Package: $name" >> $debiandir/control
    echo "Version: $version" >> $debiandir/control
    echo "Section: utils" >> $debiandir/control
    echo "Priority: optional" >> $debiandir/control
    echo "Architecture: $arch_system" >> $debiandir/control
    echo "Maintainer: cti <lrd@cti.com>" >> $debiandir/control
    echo "Description: ($time):$4" >> $debiandir/control

    echo "#!/bin/sh" >> $debiandir/postinst
    echo "echo \"update $name system.\"" >> $debiandir/postinst
    echo "echo \"update ok!\"" >> $debiandir/postinst

    echo "#!/bin/sh" >> $debiandir/postrm
    echo "echo \"remove $name system.\"" >> $debiandir/postrm
else
    echo "文件夹冲突，请删除$debiandir文件夹."
    rm -rf $current_path/$name$save_path
    exit 1
fi

#echo "复制打包数据."
cp -rf $current_path/DEBIAN $current_path/$name
cp -rf $data/* $current_path/$name$save_path/

# 创建目标路径
echo "准备打包，请等待..."
dpkg -b $current_path/$name $current_path/${name}_V${version}.${time}_${arch_system}.deb

echo "删除缓存数据."
rm -r $current_path/$name
rm -r $current_path/DEBIAN

exit 0
