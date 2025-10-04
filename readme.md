# 打包，生成ros包的deb文件
./make-install.sh --pkg [包名]   
./make-deb-ros.sh [打包目录] [打包名称] <版本> <信息描述>

# 编译安装,src文件夹下的所有包都编译安装到/userdata/lds_mower下
./catkin_make_install 