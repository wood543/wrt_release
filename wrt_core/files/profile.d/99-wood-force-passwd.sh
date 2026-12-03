# shellcheck shell=sh
# /etc/profile.d/99-wood-force-passwd.sh —— by wood 自用
# root 还没有密码时,交互登录先强制设置(最多 3 次,不锁死;非交互登录不处理)
[ -t 0 ] || return 0
[ "$(id -u)" = 0 ] || return 0
if grep -q '^root::' /etc/shadow 2>/dev/null; then
	echo ""
	echo "=== 首次登录:root 还没有密码,必须先设置(新密码只放密码管理器)==="
	_n=0
	while grep -q '^root::' /etc/shadow && [ "$_n" -lt 3 ]; do
		passwd root
		_n=$((_n + 1))
	done
	grep -q '^root::' /etc/shadow && echo "!!! 仍未设置 root 密码,请马上执行 passwd !!!"
	unset _n
fi
