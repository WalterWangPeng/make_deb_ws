#!/bin/bash
## 关掉程序
bash /userdata/shell/mower_nav_shutdown.sh
echo "程序关闭"
# 记录编译开始时间（秒级时间戳）
START_TIME=$(/userdata/shell/bin/date +%s)

rosfile=/userdata/lds_mower/setup.bash
if [ ! -f "$rosfile" ]; then
    echo "没有找到$rosfile文件."
    exit 1
fi
source $rosfile

if [  -d "$PWD/install" ]; then
    echo "删除当前目录下install"
    rm -r $PWD/install
fi

if [ ! -d "$PWD/src" ]; then
    echo "当前不是ros编译环境目录."
    exit 1
fi

catkin_make install -j4 $@

# 记录编译结束时间并计算总耗时（秒）
END_TIME=$(/userdata/shell/bin/date +%s) 
ELAPSED_TIME=$((END_TIME - START_TIME)) 
# 将总秒数转换为分钟和秒 
ELAPSED_MINUTES=$((ELAPSED_TIME / 60)) 
ELAPSED_SECONDS=$((ELAPSED_TIME % 60)) 
# 打印绿色编译时间信息
echo -e "\033[32m编译耗时: ${ELAPSED_MINUTES}分钟 ${ELAPSED_SECONDS}秒\033[0m"

exit 0
