alias grep="grep --color=auto"

_ls() {
	local -a args=(-AeFhilO@ "$@")
	ls "${args[@]}"
}

_composer() {
	local cmd
	echo
	[[ -n "$1" ]] || {
		echo "No command specified."
		echo
		return 1
	}
	case "$1" in
		outdated|update)
			cmd="$1"
			;;
		*)
			echo "Invalid command: $1"
			echo
			return 1
			;;
	esac
	for dir in */; do
		[[ -f "$dir/composer.json" ]] && {
			echo "$dir"
			(
				cd "$dir"
				composer "$cmd"
			)
			echo
			echo
		}
	done
}

_audio_info() {
	find . -type f \
		\( \
			-iname "*.flac" -o \
			-iname "*.mp3" -o \
			-iname "*.m4a" -o \
			-iname "*.wav" \
		\) \
		-exec zsh -c '
			echo "===== $1 ====="
			ffprobe -hide_banner -show_format -show_programs -show_streams -of json "$1" | jq -S .
			echo
		' zsh {} \; 2>&1
}

_flac_info() {
	for file in **/*.flac; do
		echo "===== $file ====="
		flac -tw "$file"
		metaflac --list "$file"
		echo
	done 2>&1 | perl -p0 -e '
		s/\n?^flac\s+\d+\.\d+\.\d+[\s\S]+?\n\n//gm;
		s/data:[\s\S]+?(?=\n^[\S\n])/data: [DATA]/gm;
		s/LYRICS=[\s\S]+?(?=\n^[^\S\n])/LYRICS=[LYRICS]/gm;
	'
}

_flac_edit() {
	local -a args
	local tags
	local cover
	local file
	echo
	while (( $# )); do
		case "$1" in
			-title)
				args+=(
					--remove-tag=TITLE
					--set-tag="TITLE=$2"
				)
				;;
			-artist)
				args+=(
					--remove-tag=ARTIST
					--remove-tag=ALBUMARTIST
					--set-tag="ARTIST=$2"
					--set-tag="ALBUMARTIST=$2"
				)
				;;
			-album)
				args+=(
					--remove-tag=ALBUM
					--set-tag="ALBUM=$2"
				)
				;;
			-date)
				args+=(
					--remove-tag=DATE
					--set-tag="DATE=$2"
				)
				;;
			-trackno)
				args+=(
					--remove-tag=TRACKNUMBER
					--set-tag="TRACKNUMBER=$2"
				)
				;;
			-cover)
				cover="$2"
				;;
			-f)
				file="$2"
				;;
			*)
				echo "Invalid option: $1"
				echo
				return 1
				;;
		esac
		[[ -n "$2" ]] || {
			echo "Option $1 requires an argument."
			echo
			return 1
		}
		[[ "$2" == -* ]] && {
			echo "Option $1 requires an argument but got another option: $2"
			echo
			return 1
		}
		shift 2
	done
	[[ -z "$file" || -f "$file" ]] || {
		echo "File not found: \"$file\""
		echo
		return 1
	}
	[[ -z "$cover" || -f "$cover" ]] || {
		echo "Cover file not found: \"$cover\""
		echo
		return 1
	}
	if [[ ( ${#args[@]} -gt 0 || -n "$cover" ) && -n "$file" ]]; then
		[[ ${#args[@]} -gt 0 ]] && {
			metaflac "${args[@]}" -- "$file"
			tags=$(
				printf "%s" "${args[@]}" | perl -p0 -e '
					s/--remove-tag.+?--set-tag=//gm;
					s/--set-tag=/, /gm;
					s/=(.+?)(?=,|$)/: "${1}"/gm;
				'
			)
			echo "Updated tags [$tags] for \"$file\""
			echo
		}
		[[ -n "$cover" ]] && {
			metaflac --remove --block-type=PICTURE -- "$file"
			echo "Removed existing cover from \"$file\" (if any)."
			echo
			metaflac --import-picture-from="$cover" -- "$file"
			echo "Added cover \"$cover\" to \"$file\""
			echo
		}
		metaflac --remove --block-type=PADDING --dont-use-padding -- "$file"
		echo "Removed padding from \"$file\" (if any)."
		echo
	elif [[ ${#args[@]} -gt 0 || -n "$cover" ]]; then
		[[ ${#args[@]} -gt 0 ]] && {
			find . -type f -iname "*.flac" -exec zsh -c '
				metaflac "${@:2}" -- "$1"
				tags=$(
					printf "%s" "${@:2}" | perl -p0 -e "
						s/--remove-tag.+?--set-tag=//gm;
						s/--set-tag=/, /gm;
						s/=(.+?)(?=,|\$)/: \"\${1}\"/gm;
					"
				)
				echo "Updated tags [$tags] for \"$1\""
				echo
			' zsh {} "${args[@]}" \;
		}
		[[ -n "$cover" ]] && {
			find . -type f -iname "*.flac" -exec zsh -c '
				metaflac --remove --block-type=PICTURE -- "$1"
				echo "Removed existing cover from \"$1\" (if any)."
				echo
			' zsh {} \;
			find . -type f -iname "*.flac" -exec zsh -c '
				metaflac --import-picture-from="$2" -- "$1"
				echo "Added cover \"$2\" to \"$1\""
				echo
			' zsh {} "$cover" \;
		}
		find . -type f -iname "*.flac" -exec zsh -c '
			metaflac --remove --block-type=PADDING --dont-use-padding -- "$1"
			echo "Removed padding from \"$1\" (if any)."
			echo
		' zsh {} \;
	elif [[ ${#args[@]} -eq 0 && -z "$cover" ]]; then
		echo "No changes requested."
		echo
		return 1
	else
		echo "Something went wrong. No changes made."
		echo
		return 1
	fi
}

_flac_convert() {
	local format
	local -a args
	local outputdir
	local output
	local file
	echo
	while (( $# )); do
		case "$1" in
			mp3|m4a|wav16|wav24)
				format="$1"
				shift
				;;
			-outputdir)
				outputdir="${2%/}/"
				shift 2
				;;
			-f)
				file="$2"
				shift 2
				;;
			-*)
				echo "Invalid option: $1"
				echo
				return 1
				;;
			*)
				echo "Invalid format: $1"
				echo
				return 1
				;;
		esac
	done
	if [[ -n "$format" ]]; then
		[[ -z "$outputdir" || -d "$outputdir" ]] || {
			echo "Directory not found: \"$outputdir\""
			echo
			return 1
		}
		case "$format" in
			mp3)
				args=(
					-c:a libmp3lame
					-c:v copy
					-b:a 320k
					-map "0:v?"
				)
				;;
			m4a)
				args=(
					-c:a aac_at
					-c:v copy
					-b:a 320k
					-map "0:v?"
				)
				;;
			wav16)
				args=(
					-c:a pcm_s16le
				)
				;;
			wav24)
				args=(
					-c:a pcm_s24le
				)
				;;
		esac
		args+=(
			-map 0:a
			-map_metadata 0
		)
		if [[ -n "$file" ]]; then
			[[ -f "$file" ]] || {
				echo "File not found: \"$file\""
				echo
				return 1
			}
			[[ "$file" == *.flac ]] || {
				echo "File is not in FLAC format: \"$file\""
				echo
				return 1
			}
			output="$outputdir$(basename "${file%.*}").${format[1,3]}"
			[[ -f "$output" ]] && {
				echo "Output file \"$output\" already exists. Skipped conversion."
				echo
				return 1
			}
			if ffmpeg -i "$file" -hide_banner "${args[@]}" "$output"; then
				echo "Converted \"$file\" to $format as \"$output\""
				echo
			else
				rm -f "$output"
				echo "Failed to convert file: \"$file\""
				echo
				return 1
			fi
		else
			find . -type f -iname "*.flac" -exec zsh -c '
				output="$3$(basename "${1%.*}").${2[1,3]}"
				if [[ -f "$output" ]]; then
					echo "Output file \"$output\" already exists. Skipped conversion."
					echo
				else
					if ffmpeg -i "$1" -hide_banner "${@:4}" "$output"; then
						echo "Converted \"$1\" to $2 as \"$output\""
						echo
					else
						rm -f "$output"
						echo "Failed to convert file: \"$1\""
						echo
					fi
				fi
			' zsh {} "$format" "$outputdir" "${args[@]}" \;
		fi
	else
		echo "No format specified. No changes made."
		echo
		return 1
	fi
}

_vscode_open_all() {
	find . -type d \
		\( \
			-iname "node_modules" -o \
			-iname "vendor" \
		\) \
		-prune -o -type f \
		\( \
			-iname "*.cjs" -o \
			-iname "*.conf" -o \
			-iname "*.css" -o \
			-iname "*.html" -o \
			-iname "*.js" -o \
			-iname "*.json" -o \
			-iname "*.md" -o \
			-iname "*.mjs" -o \
			-iname "*.php" -o \
			-iname "*.txt" -o \
			-iname "*.xml" \
		\) \
		-exec open -a "Visual Studio Code" {} \;
}

_vscode_compare_defaults() {
	local file="$1"
	local settings="/Users/kylehorkley/Library/Application Support/Code/User/settings.json"
	[[ -n "$file" ]] || {
		echo "No defaults file specified."
		echo
		return 1
	}
	[[ -f "$file" ]] || {
		echo "File not found: \"$file\""
		echo
		return 1
	}
	jq -Ss '
		def prune($keep):
			if (. | type) == "object" and ($keep | type) == "object" then
				with_entries(
					.key as $key | select($keep | has($key)) | .value |= prune($keep[$key])
				)
			else .
			end;
		.[0] as $defaults | .[1] as $settings | $defaults | prune($settings)
	' "$file" "$settings" 2>&1
}

_system_prefs() {
	local lastcmd="_prefs_clean"
	[[ "$1" == "-noclean" ]] && lastcmd="cat"
	sudo find \
		"/Library/LaunchAgents" \
		"/Library/LaunchDaemons" \
		"/Library/Managed Preferences" \
		"/Library/Preferences" \
		-iname "*.plist" -print | sort | while IFS= read -r file; do
			echo "===== $file ====="
			sudo plutil -p "$file"
			echo
		done | $lastcmd
}

_user_prefs() {
	local lastcmd="_prefs_clean"
	[[ "$1" == "-noclean" ]] && lastcmd="cat"
	sudo find \
		"/Users/kylehorkley/Library/LaunchAgents" \
		"/Users/kylehorkley/Library/Preferences" \
		"/Users/kylehorkley/Library/SyncedPreferences" \
		-iname "*.plist" -print | sort | while IFS= read -r file; do
			echo "===== $file ====="
			sudo plutil -p "$file"
			echo
		done | $lastcmd
}

_app_prefs() {
	local lastcmd="_prefs_clean"
	[[ "$1" == "-noclean" ]] && lastcmd="cat"
	sudo find \
		"/Library/Application Support" \
		"/Users/kylehorkley/Library/Application Support" \
		"/Users/kylehorkley/Library/Containers" \
		"/Users/kylehorkley/Library/Daemon Containers" \
		"/Users/kylehorkley/Library/Group Containers" \
		-iname "*.plist" \
		! -iname "com.apple.security*.plist" \
		\( \
			-path "/Library/Application Support/*" -o \
			-path "/Users/kylehorkley/Library/Application Support/*" -o \
			-path "/Users/kylehorkley/Library/Containers/*/Library/Preferences/*" -o \
			-path "/Users/kylehorkley/Library/Daemon Containers/*/Library/Preferences/*" -o \
			-path "/Users/kylehorkley/Library/Group Containers/*/Library/Preferences/*" \
		\) \
		-print | sort | while IFS= read -r file; do
			echo "===== $file ====="
			sudo plutil -p "$file"
			echo
		done | $lastcmd
}

_instagram_format() {
	mv following.json following.txt
	mv followers_1.json followers.txt
	find . -type f \
		\( \
			-iname "following.txt" -o \
			-iname "followers.txt" \
		\) \
		-exec zsh -c '
			perl -p0i -e "
				s/^(?:(?!\s*\"(?:title|value)\b\": \"[^\"]).*\n?|\s*\"(?:title|value)\b\": \"(.+)\",)/\${1}/gm;
			" "$1"
			sort -f -o "$1" "$1"
			perl -p0i -e "
				s/\n\z//gm;
			" "$1"
		' zsh {} \;
}
