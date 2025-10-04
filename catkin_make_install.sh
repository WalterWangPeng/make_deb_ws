## 关掉程序
bash /userdata/shell/mower_nav_shutdown.sh
echo "程序关闭"
# 记录编译开始时间（秒级时间戳）
START_TIME=$(/userdata/shell/bin/date +%s)
source /userdata/lds_mower/setup.bash 
catkin_make install -DCMAKE_INSTALL_PREFIX=/userdata/lds_mower -j3
cp /userdata/lds_mower/setup.bash_bak /userdata/lds_mower/setup.bash
echo -e "\033[32m/userdata/lds_mower/setup.bash:\033[0m "
cat /userdata/lds_mower/setup.bash
# 记录编译结束时间并计算总耗时（秒）
END_TIME=$(/userdata/shell/bin/date +%s) 
ELAPSED_TIME=$((END_TIME - START_TIME)) 
# 将总秒数转换为分钟和秒 
ELAPSED_MINUTES=$((ELAPSED_TIME / 60)) 
ELAPSED_SECONDS=$((ELAPSED_TIME % 60)) 
# 打印绿色编译时间信息
echo -e "\033[32m编译耗时: ${ELAPSED_MINUTES}分钟 ${ELAPSED_SECONDS}秒\033[0m"
## 启动程序
bash /userdata/shell/mower_nav_bringup.sh

