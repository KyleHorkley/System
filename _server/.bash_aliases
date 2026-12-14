export PAGER=cat
export AWS_PAGER=""
export BAT_PAGING=never
export DELTA_PAGER=cat
export GIT_PAGER=cat
export MANPAGER=cat
export SYSTEMD_PAGER=cat

alias sudo="sudo "
alias systemctl="systemctl --no-pager"

_color() {
	local color="$1"

	[[ -z "$color" ]] && {
		echo
		_error "No color specified for $(_color M "_color") function."
		echo

		return 1
	}

	local text="$2"

	[[ -z "$text" ]] && {
		echo
		_error "No text specified for $(_color M "_color") function."
		echo

		return 1
	}

	case "$color" in
		R)
			color="31"
			;;

		Y)
			color="33"
			;;

		G)
			color="32"
			;;

		C)
			color="36"
			;;

		B)
			color="34"
			;;

		M)
			color="35"
			;;

		*)
			echo
			_error "Invalid color: $(_color M "$color")"
			echo

			return 1
			;;
	esac

	printf "\e[%sm%s\e[0m" "$color" "$text"
}

_error() {
	local message="$1"

	[[ -z "$message" ]] && {
		echo
		_error "No message specified for $(_color M "_error") function."
		echo

		return 1
	}

	printf "%s\n" "$(_color R "[${2:-ERROR}]") $message"
}

_warning() {
	local message="$1"

	[[ -z "$message" ]] && {
		echo
		_error "No message specified for $(_color M "_warning") function."
		echo

		return 1
	}

	printf "%s\n" "$(_color Y "[${2:-WARNING}]") $message"
}

_success() {
	local message="$1"

	[[ -z "$message" ]] && {
		echo
		_error "No message specified for $(_color M "_success") function."
		echo

		return 1
	}

	printf "%s\n" "$(_color G "[${2:-SUCCESS}]") $message"
}

_heading() {
	local heading="$1"

	[[ -z "$heading" ]] && {
		echo
		_error "No heading specified for $(_color M "_heading") function."
		echo

		return 1
	}

	printf "%s\n" "$(_color C "===== $heading =====")"
}

_ls() {
	echo

	local output

	output=$(sudo ls -AFhil "$@" 2>&1) || {
		echo
		printf "%s\n" "${output:-(No error output from command(s): $(_color M "ls"))}"
		echo
		_error "Failed to list files."
		echo
		echo

		return 1
	}

	[[ -z "$output" ]] && {
		echo "No files found."
		echo

		return 1
	}

	printf "%s\n" "$output"
	echo
}

_op() {
	echo

	local file="$1"

	[[ -z "$file" ]] && {
		_error "No file specified."
		echo

		return 1
	}

	local output

	output=$(sudo stat --printf="$(_color B "[Owner/group]") %U : %G\n$(_color B "[Permissions]") %03a\n$(_color B "[Type]") %F" -- "$file" 2>&1) || {
		echo
		printf "%s\n" "${output:-(No error output from command(s): $(_color M "stat"))}"
		echo
		_error "Failed to retrieve information for file: $(_color M "$file")"
		echo
		echo

		return 1
	}

	printf "%s\n" "$output"
	echo
}

_verify_system() {
	local -

	set -o pipefail
	echo

	local mode="$1"

	[[ -n "$mode" ]] && case "$mode" in
		-detailed|-verbose|-d|-v)
			mode="${mode#-}"
			[[ "$mode" == "d" ]] && mode="detailed"
			[[ "$mode" == "v" ]] && mode="verbose"
			;;

		help)
			echo "Usage: $(_color M "_verify_system") [{$(_color M "-detailed")|$(_color M "-d")} | {$(_color M "-verbose")|$(_color M "-v")}]"
			echo

			return 0
			;;

		*)
			_error "Invalid option: $(_color M "$mode")"
			echo

			return 1
			;;
	esac

	local website_name

	local -A websites=(
		[pacifictide]="pacifictideclothing.com"
		[kylehorkley]="kylehorkley.com"
		[gl]="glelectricservice.com"
		[meilylarson]="meilylarson.com"
		[moultonlab]="moultongeneticslab.com"
	)

	local -a certs
	local -a keys
	local -a website_root_dirs
	local website_file
	local metadata
	local -a website_all_files
	local -A actual_values
	local -a errors
	local -A additional_checks

	for website_name in "${!websites[@]}"; do
		certs+=("/etc/ssl/certs/${websites[$website_name]%.*}.crt|root:root|644|file")
		keys+=("/etc/ssl/private/${websites[$website_name]%.*}.key|root:root|600|file")
		website_root_dirs+=("/var/www/$website_name|ubuntu:www-data|2755|dir")

		while IFS= read -r -d "" website_file && IFS= read -r -d "" metadata; do
			case "${metadata##*|}" in
				f)
					website_all_files+=("$website_file|ubuntu:www-data|644|file")
					metadata="${metadata%|*}|file"
					actual_values[$website_file]="$metadata"
					;;

				d)
					website_all_files+=("$website_file|ubuntu:www-data|2755|dir")
					metadata="${metadata%|*}|dir"
					actual_values[$website_file]="$metadata"
					;;

				l)
					errors+=("Unexpected symlink found: $(_color M "$website_file")")
					;;

				*)
					errors+=("Unknown file type: $(_color M "$website_file")")
					;;
			esac
		done < <(sudo find "/var/www/$website_name" -mindepth 1 -printf "%p\0%u:%g|%m|%y\0" 2>/dev/null)

		wait "$!" || errors+=("Error(s) occurred while checking files in: $(_color M "/var/www/$website_name")")
		additional_checks["apache2ctl -S 2>&1 | grep -cE \"^\s*alias www\.${websites[$website_name]//./\\.}\$\""]="2"
		additional_checks["apache2ctl -S 2>&1 | grep -E \"^\s*port 443 namevhost ${websites[$website_name]//./\\.}\""]="*([[:blank:]])port 443 namevhost ${websites[$website_name]} (/etc/apache2/apache2.conf:+([[:digit:]]))"
		additional_checks["apache2ctl -S 2>&1 | grep -E \"^\s*port 80 namevhost ${websites[$website_name]//./\\.}\""]="*([[:blank:]])port 80 namevhost ${websites[$website_name]} (/etc/apache2/apache2.conf:+([[:digit:]]))"
		additional_checks["bash -c 'cert=\$(openssl x509 -in /etc/ssl/certs/${websites[$website_name]%.*}.crt -noout -pubkey) && key=\$(openssl pkey -in /etc/ssl/private/${websites[$website_name]%.*}.key -passin pass: -pubout) && [[ -n \"\$cert\" && -n \"\$key\" && \"\$cert\" == \"\$key\" ]]'"]="(exit status 0)"
		additional_checks["openssl pkey -in /etc/ssl/private/${websites[$website_name]%.*}.key -passin pass: -check -noout"]="Key is valid"
		additional_checks["openssl x509 -in /etc/ssl/certs/${websites[$website_name]%.*}.crt -noout -checkend 2592000"]="Certificate will not expire"
		additional_checks["openssl x509 -in /etc/ssl/certs/${websites[$website_name]%.*}.crt -noout -checkhost ${websites[$website_name]}"]="Hostname ${websites[$website_name]} does match certificate"
		additional_checks["openssl x509 -in /etc/ssl/certs/${websites[$website_name]%.*}.crt -noout -checkhost www.${websites[$website_name]}"]="Hostname www.${websites[$website_name]} does match certificate"
	done

	local php_version

	php_version=$(sudo php -r "echo PHP_MAJOR_VERSION,\".\",PHP_MINOR_VERSION;" 2>&1) && [[ "$php_version" == +([[:digit:]]).+([[:digit:]]) ]] || {
		php_version="${php_version#$'\n'}"
		echo
		printf "%s\n" "${php_version:-(No error output from command(s): $(_color M "php"))}"
		echo
		_error "Failed to retrieve PHP version."
		echo
		echo

		return 1
	}

	local -a checks=(
		"/|root:root|755|dir"
		"/etc|root:root|755|dir"
		"/etc/apache2|root:root|755|dir"
		"/etc/apache2/apache2.conf|root:root|644|file"
		"/etc/apt|root:root|755|dir"
		"/etc/apt/apt.conf.d|root:root|755|dir"
		"/etc/apt/apt.conf.d/01autoremove|root:root|644|file"
		"/etc/apt/apt.conf.d/10periodic|root:root|644|file"
		"/etc/apt/apt.conf.d/20auto-upgrades|root:root|644|file"
		"/etc/apt/apt.conf.d/50unattended-upgrades|root:root|644|file"
		"/etc/bash.bashrc|root:root|644|file"
		"/etc/group|root:root|644|file"
		"/etc/gshadow|root:shadow|640|file"
		"/etc/hosts|root:root|644|file"
		"/etc/passwd|root:root|644|file"
		"/etc/php|root:root|755|dir"
		"/etc/php/$php_version|root:root|755|dir"
		"/etc/php/$php_version/fpm|root:root|755|dir"
		"/etc/php/$php_version/fpm/php.ini|root:root|644|file"
		"/etc/profile|root:root|644|file"
		"/etc/shadow|root:shadow|640|file"
		"/etc/ssh|root:root|755|dir"
		"/etc/ssh/sshd_config|root:root|644|file"
		"/etc/ssl|root:root|755|dir"
		"/etc/ssl/certs|root:root|755|dir"
		"${certs[@]}"
		"/etc/ssl/private|root:ssl-cert|700|dir"
		"${keys[@]}"
		"/etc/sudoers|root:root|440|file"
		"/etc/sudoers.d|root:root|750|dir"
		"/home|root:root|755|dir"
		"/home/ubuntu|ubuntu:ubuntu|750|dir"
		"/home/ubuntu/.bash_aliases|ubuntu:ubuntu|644|file"
		"/home/ubuntu/.bashrc|ubuntu:ubuntu|644|file"
		"/home/ubuntu/.profile|ubuntu:ubuntu|644|file"
		"/home/ubuntu/.ssh|ubuntu:ubuntu|700|dir"
		"/home/ubuntu/.ssh/authorized_keys|ubuntu:ubuntu|600|file"
		"/root|root:root|700|dir"
		"/tmp|root:root|1777|dir"
		"/var|root:root|755|dir"
		"/var/log|root:syslog|775|dir"
		"/var/log/apache2|root:adm|750|dir"
		"/var/log/apache2/access.log|root:adm|640|file"
		"/var/log/apache2/error.log|root:adm|640|file"
		"/var/log/php$php_version-fpm.log|root:root|600|file"
		"/var/log/syslog|syslog:adm|640|file"
		"/var/tmp|root:root|1777|dir"
		"/var/www|root:root|755|dir"
		"${website_root_dirs[@]}"
		"${website_all_files[@]}"
	)

	local current_check
	local check
	local expected
	local actual
	local status
	local failure_count
	local -a checked
	local -a expected_values
	local -a statuses

	for current_check in "${checks[@]}"; do
		check="${current_check%%|*}"
		expected="${current_check#*|}"

		if [[ -v "actual_values[$check]" ]]; then
			actual="${actual_values[$check]}"
		else
			actual=$(sudo stat -c "%U:%G|%a|%F" -- "$check" 2>/dev/null) || actual="Unable to retrieve information."

			case "${actual##*|}" in
				"regular file"|"regular empty file")
					actual="${actual%|*}|file"
					;;

				directory)
					actual="${actual%|*}|dir"
					;;
			esac

			actual_values[$check]="$actual"
		fi

		if [[ "$actual" == "$expected" ]]; then
			status="pass"
		else
			status="fail"
			(( failure_count++ ))
		fi

		checked+=("$check")
		expected_values+=("$expected")
		statuses+=("$status")
	done

	additional_checks+=(
		["-i umask"]="0022"
		["-iu ubuntu umask"]="0022"
		["apache2ctl -S 2>&1 | grep -E \"^Group:\""]="Group: name=\"www-data\" id=33"
		["apache2ctl -S 2>&1 | grep -E \"^ServerRoot:\""]="ServerRoot: \"/etc/apache2\""
		["apache2ctl -S 2>&1 | grep -E \"^User:\""]="User: name=\"www-data\" id=33"
		["apache2ctl configtest"]="Syntax OK"
		["apt-config dump APT::Periodic::AutocleanInterval"]="APT::Periodic::AutocleanInterval \"1\";"
		["apt-config dump APT::Periodic::Download-Upgradeable-Packages"]="APT::Periodic::Download-Upgradeable-Packages \"0\";"
		["apt-config dump APT::Periodic::Unattended-Upgrade"]="APT::Periodic::Unattended-Upgrade \"1\";"
		["apt-config dump APT::Periodic::Update-Package-Lists"]="APT::Periodic::Update-Package-Lists \"1\";"
		["bash -c umask"]="0022"
		["bash -n /etc/bash.bashrc"]="(exit status 0)"
		["bash -n /etc/profile"]="(exit status 0)"
		["bash -n /home/ubuntu/.bash_aliases"]="(exit status 0)"
		["bash -n /home/ubuntu/.bashrc"]="(exit status 0)"
		["bash -n /home/ubuntu/.profile"]="(exit status 0)"
		["dpkg --audit"]=""
		["grep -E \"^Subsystem\" /etc/ssh/sshd_config"]="Subsystem+([[:blank:]])sftp+([[:blank:]])/usr/lib/openssh/sftp-server -u 0022"
		["grep -E \"^umask\" /etc/bash.bashrc"]="umask 0022"
		["grep -E \"^umask\" /etc/profile"]="umask 0022"
		["php-fpm$php_version -t 2>&1 | perl -p -e \"s/^\\[[^]]+\\] (?=NOTICE:)//;\""]="NOTICE: configuration file /etc/php/$php_version/fpm/php-fpm.conf test is successful"
		["ss -H -ltn \"sport = :22\" | grep -Eo \"^LISTEN.+:22\""]="LISTEN*:22"
		["ss -H -ltn \"sport = :443\" | grep -Eo \"^LISTEN.+:443\""]="LISTEN*:443"
		["ss -H -ltn \"sport = :80\" | grep -Eo \"^LISTEN.+:80\""]="LISTEN*:80"
		["sshd -T | grep -E \"^permitrootlogin\""]="permitrootlogin no"
		["sshd -t"]="(exit status 0)"
		["stat -c %F /run/php/php$php_version-fpm.sock"]="socket"
		["systemctl is-active apache2"]="active"
		["systemctl is-active apt-daily-upgrade.timer"]="active"
		["systemctl is-active apt-daily.timer"]="active"
		["systemctl is-active php$php_version-fpm"]="active"
		["systemctl is-active ssh"]="active"
		["systemctl is-enabled apache2"]="enabled"
		["systemctl is-enabled apt-daily-upgrade.timer"]="enabled"
		["systemctl is-enabled apt-daily.timer"]="enabled"
		["systemctl is-enabled php$php_version-fpm"]="enabled"
		["systemctl is-system-running"]="running"
		["systemctl show --property=NeedDaemonReload --value apache2"]="no"
		["systemctl show --property=NeedDaemonReload --value php$php_version-fpm"]="no"
		["systemctl show --property=NFailedUnits --value"]="0"
		["systemctl show --property=UMask --value apache2"]="0022"
		["systemctl show --property=UMask --value php$php_version-fpm"]="0022"
		["timedatectl show -p NTPSynchronized --value"]="yes"
		["visudo -c 2>&1 | grep -Ev \"^/etc/sudoers\.d/[^:]+: parsed OK\$\""]="/etc/sudoers: parsed OK"
	)

	local php_fpm_modules
	local php_module

	local -a php_required_modules=(
		ctype
		curl
		dom
		filter
		hash
		mbstring
		openssl
		xmlwriter
	)

	if php_fpm_modules=$(sudo php-fpm"$php_version" -m 2>&1); then
		for php_module in "${php_required_modules[@]}"; do
			additional_checks["grep -Fx -- \"$php_module\" <<< \"\$php_fpm_modules\""]="$php_module"
		done
	else
		php_fpm_modules="${php_fpm_modules#$'\n'}"
		errors+=("Failed to retrieve PHP-FPM modules: $(_color M "${php_fpm_modules:-(no output)}")")
	fi

	local php_cli_modules

	if php_cli_modules=$(sudo php -m 2>&1); then
		for php_module in "${php_required_modules[@]}"; do
			additional_checks["grep -Fx -- \"$php_module\" <<< \"\$php_cli_modules\""]="$php_module"
		done
	else
		php_cli_modules="${php_cli_modules#$'\n'}"
		errors+=("Failed to retrieve PHP CLI modules: $(_color M "${php_cli_modules:-(no output)}")")
	fi

	local additional_check

	for additional_check in "${!additional_checks[@]}"; do
		expected="${additional_checks[$additional_check]}"

		if actual=$(eval "sudo $additional_check" 2>&1) && { [[ "$expected" != "(exit status 0)" && "$actual" == $expected ]] || [[ "$expected" == "(exit status 0)" && -z "$actual" ]] }; then
			status="pass"
		else
			status="fail"
			(( failure_count++ ))
		fi

		checked+=("$additional_check")
		expected_values+=("$expected")
		statuses+=("$status")
		actual_values[$additional_check]="$actual"
	done

	[[ "$mode" == "detailed" || "$mode" == "verbose" ]] && {
		echo
		_heading "Tests"
		echo

		local index
		local label

		for index in "${!checked[@]}"; do
			check="${checked[index]}"
			label="$check"
			[[ "$check" == /* ]] && label="$(_color M "Ownership & permissions:") $check"

			case "${statuses[index]}" in
				pass)
					_success "$label" "PASS"
					;;

				fail)
					_error "$label" "FAIL"
					;;
			esac

			[[ "$mode" == "verbose" ]] && {
				expected="${expected_values[index]//|/ | }"
				actual="${actual_values[$check]//|/ | }"
				printf "%s\n" "$(_color B "[Expected]") ${expected:-(blank)}"
				printf "%s\n" "$(_color B "[Actual]") ${actual:-(blank)}"
				echo
			}
		done

		local error

		for error in "${errors[@]}"; do
			_error "$error"
		done

		[[ "$mode" == "detailed" ]] || (( ${#errors[@]} )) && echo
		echo
		_heading "Results"
		echo
	}

	local total_errors=$(( failure_count+${#errors[@]} ))

	if (( total_errors )); then
		local -a error_words=("errors" "error")

		_error "$(( ${#checked[@]}-failure_count ))/${#checked[@]} checks passed with ${#errors[@]} additional ${error_words[${#errors[@]} == 1]}." "FAILED ($total_errors ${error_words[total_errors == 1]})"
	else
		_success "All checks passed with no errors." "PASSED"
	fi

	echo
	[[ "$mode" == "detailed" || "$mode" == "verbose" ]] && echo

	return $(( total_errors > 0 ))
}
