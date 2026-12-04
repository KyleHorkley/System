source "/Users/kylehorkley/Library/CloudStorage/Dropbox/Home/zshrc_private"

export PAGER=cat
export BAT_PAGING=never
export DELTA_PAGER=cat
export GIT_PAGER=cat
export MANPAGER=cat

alias sudo="sudo "
alias grep="grep --color=auto"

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

	print -r -- "$(_color R "[${2:-ERROR}]") $message"
}

_warning() {
	local message="$1"

	[[ -z "$message" ]] && {
		echo
		_error "No message specified for $(_color M "_warning") function."
		echo

		return 1
	}

	print -r -- "$(_color Y "[${2:-WARNING}]") $message"
}

_success() {
	local message="$1"

	[[ -z "$message" ]] && {
		echo
		_error "No message specified for $(_color M "_success") function."
		echo

		return 1
	}

	print -r -- "$(_color G "[${2:-SUCCESS}]") $message"
}

_heading() {
	local heading="$1"

	[[ -z "$heading" ]] && {
		echo
		_error "No heading specified for $(_color M "_heading") function."
		echo

		return 1
	}

	print -r -- "$(_color C "===== $heading =====")"
}

_ls() {
	echo

	local output

	output=$(ls -AeFhilO@ "$@" 2>&1) || {
		echo
		print -r -- "${output:-(No error output from command(s): $(_color M "ls"))}"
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

	print -r -- "$output"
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

	output=$(stat -f "$(_color B "[Owner/group]") %Su : %Sg\n$(_color B "[Permissions]") %OMp%03OLp\n$(_color B "[Type]") %HT" -- "$file" 2>&1) || {
		echo
		print -r -- "${output:-(No error output from command(s): $(_color M "stat"))}"
		echo
		_error "Failed to retrieve information for file: $(_color M "$file")"
		echo
		echo

		return 1
	}

	output="${output/ 0/ }"
	print -r -- "$output"
	echo
}

_composer() {
	setopt local_options extended_glob

	echo

	local cmd="$1"

	[[ -z "$cmd" ]] && {
		_error "No command specified."
		echo

		return 1
	}

	case "$cmd" in
		outdated|update)
			local dir
			local -a dirs

			for dir in ./ */(N); do
				[[ -f "${dir}composer.json" ]] && dirs+=("$dir")
			done

			(( $#dirs )) || {
				_error "No directories containing $(_color M "composer.json") found."
				echo

				return 1
			}

			local up_to_date_message
			local update_message

			if [[ "$cmd" == "outdated" ]]; then
				up_to_date_message="Everything up to date"
				update_message="[^[:space:]]##[[:blank:]]##<->.<->.<->[[:blank:]]##[~!][[:blank:]]##<->.<->.<->"
			elif [[ "$cmd" == "update" ]]; then
				up_to_date_message="Nothing to install, update or remove"
				update_message="(v|)<->.<->.<->[[:blank:]]##=>[[:blank:]]##(v|)<->.<->.<->"
			fi

			local output
			local MATCH MBEGIN MEND
			local status_message

			for dir in "${dirs[@]}"; do
				echo
				_heading "$dir"
				echo

				output=$({ cd -- "$dir" && composer "$cmd" } 2>&1) || {
					print -r -- "${${output#$'\n'}:-(No error output from command(s): $(_color M "composer $cmd"))}"
					echo
					_error "Failed to run $(_color M "composer $cmd") in directory: $(_color M "$dir")"
					echo
					echo

					return 1
				}

				if [[ "$cmd" == "outdated" ]]; then
					output="${output//$up_to_date_message/$(_color G "Everything is up to date.")}"
					output="${output//(#m)${~update_message}/$(_color Y "$MATCH")}"
				elif [[ "$cmd" == "update" ]]; then
					if [[ "$output" == *${~update_message}* ]]; then
						status_message="$(_color G "Updates applied successfully.")"
					elif [[ "$output" == *"$up_to_date_message"* ]]; then
						status_message="$(_color Y "No updates available.")"
					fi
				fi

				print -r -- "${output#$'\n'}"

				[[ -n "$status_message" ]] && {
					echo
					echo "$status_message"
				}

				echo
				[[ "$cmd" == "update" ]] && status_message=""
			done
			;;

		help)
			echo "Usage: $(_color M "_composer") {$(_color M "outdated")|$(_color M "update")}"
			;;

		*)
			_error "Invalid command: $(_color M "$cmd")"
			echo

			return 1
			;;
	esac

	echo
}

_audio_info() {
	setopt local_options no_case_glob pipe_fail

	echo

	local option="$1"
	local -a files

	if [[ -n "$option" ]]; then
		case "$option" in
			-file|-f)
				local file="$2"

				[[ -z "$file" ]] && {
					_error "No file specified for $(_color M "-file") option."
					echo

					return 1
				}

				[[ -f "$file" ]] || {
					_error "File not found: $(_color M "$file")"
					echo

					return 1
				}

				files=("$file")
				;;

			help)
				echo "Usage: $(_color M "_audio_info") [{$(_color M "-file")|$(_color M "-f")} <$(_color B "file")>]"
				echo

				return 0
				;;

			*)
				_error "Invalid option: $(_color M "$option")"
				echo

				return 1
				;;
		esac
	else
		files=(**/*.(flac|mp3|m4a|wav)(.N))

		(( $#files )) || {
			_error "No audio files found."
			echo

			return 1
		}
	fi

	local current_file
	local output
	local error_count

	for current_file in "${files[@]}"; do
		echo
		_heading "$current_file"
		echo

		output=$({ ffprobe -hide_banner -show_format -show_programs -show_streams -of json -- "$current_file" | jq -S . } 2>&1) || {
			print -r -- "${output:-(No error output from command(s): $(_color M "ffprobe | jq"))}"
			echo
			_error "Failed to retrieve audio information for file: $(_color M "$current_file")"
			echo
			(( error_count++ ))

			continue
		}

		print -r -- "$output"
		echo
	done

	echo

	return $(( error_count > 0 ))
}

_flac() {
	setopt local_options no_case_glob pipe_fail

	echo

	local cmd="$1"

	[[ -z "$cmd" ]] && {
		_error "No command specified."
		echo

		return 1
	}

	[[ "$cmd" != (info|edit|convert|help) ]] && {
		_error "Invalid command: $(_color M "$cmd")"
		echo

		return 1
	}

	[[ "$cmd" == "help" ]] && {
		cat <<-HELP
			Usage: $(_color M "_flac") {$(_color M "info")|$(_color M "edit")|$(_color M "convert")} [<$(_color B "options")>]
			    <$(_color B "options")>: [$(_color M "-file") <$(_color B "file")>]
			        $(_color M "edit"): <$(_color B "edit_option")> [<$(_color B "edit_option")> ...]
			            <$(_color B "edit_option")>: {{$(_color M "-title")|$(_color M "-artist")|$(_color M "-album")|$(_color M "-date")|$(_color M "-trackno")} <$(_color B "value")> | $(_color M "-cover") <$(_color B "file")>}
			        $(_color M "convert"): $(_color M "-format") {$(_color M "mp3")|$(_color M "m4a")|$(_color M "wav16")|$(_color M "wav24")} [{$(_color M "-outputdir")|$(_color M "-o")} <$(_color B "directory")>]
		HELP

		echo

		return 0
	}

	shift

	local -a args=("$@")
	local file_index="${args[(Ie)-file]}"
	local -a files

	if (( file_index )); then
		local file="${args[file_index+1]}"

		args[file_index,file_index+1]=()

		[[ -z "$file" ]] && {
			_error "No file specified for $(_color M "-file") option."
			echo

			return 1
		}

		[[ -f "$file" ]] || {
			_error "File not found: $(_color M "$file")"
			echo

			return 1
		}

		[[ "${file:l}" != *.flac ]] && {
			_error "File is not in FLAC format: $(_color M "$file")"
			echo

			return 1
		}

		files=("$file")
	else
		files=(**/*.flac(.N))

		(( $#files )) || {
			_error "No FLAC files found."
			echo

			return 1
		}
	fi

	local current_file
	local output
	local -a flac_args
	local remove

	case "$cmd" in
		info)
			local file_info

			file_info=$(
				for current_file in "${files[@]}"; do
					_heading "$current_file"
					echo

					output=$(flac -tw -- "$current_file" 2>&1) || {
						print -r -- "${output:-(No error output from command(s): $(_color M "flac"))}"

						exit 1
					}

					print -r -- "$output"
					echo

					output=$(metaflac --list -- "$current_file" 2>&1) || {
						echo
						print -r -- "${output:-(No error output from command(s): $(_color M "metaflac"))}"

						exit 1
					}

					print -r -- "$output"
					echo
					echo
				done 2>&1 | perl -p0 -e "
					s/\n?^flac\s+\d+\.\d+\.\d+[\s\S]+?\n\n//gm;
					s/data:[\s\S]+?(?=\n^[\S\n])/data: [DATA]/gm;
					s/LYRICS=[\s\S]+?(?=\n^[^\S\n])/LYRICS=[LYRICS]/gm;
				" 2>&1
			) || {
				echo
				print -r -- "$file_info"
				echo
				_error "Failed to retrieve FLAC information."
				echo
				echo

				return 1
			}

			echo
			print -r -- "$file_info"
			echo
			;;

		edit)
			local cover

			while (( $#args )); do
				case "${args[1]}" in
					-title)
						flac_args+=(
							--remove-tag=TITLE
							--set-tag="TITLE=${args[2]}"
						)
						;;

					-artist)
						flac_args+=(
							--remove-tag=ARTIST
							--remove-tag=ALBUMARTIST
							--set-tag="ARTIST=${args[2]}"
							--set-tag="ALBUMARTIST=${args[2]}"
						)
						;;

					-album)
						flac_args+=(
							--remove-tag=ALBUM
							--set-tag="ALBUM=${args[2]}"
						)
						;;

					-date)
						flac_args+=(
							--remove-tag=DATE
							--set-tag="DATE=${args[2]}"
						)
						;;

					-trackno)
						flac_args+=(
							--remove-tag=TRACKNUMBER
							--set-tag="TRACKNUMBER=${args[2]}"
						)
						;;

					-cover)
						cover="${args[2]}"
						;;

					*)
						_error "Invalid option: $(_color M "${args[1]}")"
						echo

						return 1
						;;
				esac

				[[ -z "${args[2]}" ]] && {
					_error "Option $(_color M "${args[1]}") requires a value."
					echo

					return 1
				}

				[[ "${args[2]}" == -* ]] && {
					_error "Option $(_color M "${args[1]}") requires a value but got another option: $(_color M "${args[2]}")"
					echo

					return 1
				}

				shift 2 args
			done

			[[ -z "$cover" || -f "$cover" ]] || {
				_error "Cover file not found: $(_color M "$cover")"
				echo

				return 1
			}

			(( $#flac_args )) || [[ -n "$cover" ]] || {
				_error "No changes requested."
				echo

				return 1
			}

			local total_steps=4

			(( $#flac_args )) && (( total_steps++ ))
			[[ -n "$cover" ]] && (( total_steps+=2 ))

			local step_count
			local temp
			local copy
			local tags
			local move

			for current_file in "${files[@]}"; do
				step_count=1
				echo
				_heading "$current_file"
				echo

				temp=$(mktemp -- "$current_file.tmp.XXXXXX" 2>&1) || {
					print -r -- "${temp:-(No error output from command(s): $(_color M "mktemp"))}"
					echo
					_error "Failed to create temporary file for file: $(_color M "$current_file")"
					echo

					continue
				}

				print -r -- "$(_color B "($step_count/$total_steps):") Temporary file created: $(_color M "$temp")"
				(( step_count++ ))
				echo

				copy=$(cp -p -- "$current_file" "$temp" 2>&1) || {
					echo
					print -r -- "${copy:-(No error output from command(s): $(_color M "cp"))}"
					echo
					_error "Failed to copy data from file $(_color M "$current_file") to temporary file: $(_color M "$temp")"

					remove=$(rm -f -- "$temp" 2>&1) || {
						echo
						echo
						print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
						echo
						_error "Failed to remove temporary file: $(_color M "$temp")"
					}

					echo

					continue
				}

				print -r -- "$(_color B "($step_count/$total_steps):") Copied data from file $(_color M "$current_file") to temporary file: $(_color M "$temp")"
				(( step_count++ ))

				(( $#flac_args )) && {
					echo

					output=$(metaflac "${flac_args[@]}" -- "$temp" 2>&1) || {
						echo
						print -r -- "${output:-(No error output from command(s): $(_color M "metaflac"))}"
						echo
						_error "Failed to update tags for temporary file: $(_color M "$temp")"

						remove=$(rm -f -- "$temp" 2>&1) || {
							echo
							echo
							print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
							echo
							_error "Failed to remove temporary file: $(_color M "$temp")"
						}

						echo

						continue
					}

					if tags=$(
						printf "%s\n" "${flac_args[@]}" | perl -n -e '
							if (/^--set-tag=([^=]+)=(.*)$/) {
								print ", " if $seen++;
								print "$1: \"$2\"";
							}
						'
					); then
						tags=$(_color M "$tags")
					else
						tags=$(_color Y "(unknown)")
					fi

					print -r -- "$(_color B "($step_count/$total_steps):") Updated tags [$tags] for temporary file: $(_color M "$temp")"
					(( step_count++ ))
				}

				[[ -n "$cover" ]] && {
					echo

					output=$(metaflac --remove --block-type=PICTURE -- "$temp" 2>&1) || {
						echo
						print -r -- "${output:-(No error output from command(s): $(_color M "metaflac"))}"
						echo
						_error "Failed to remove existing cover from temporary file: $(_color M "$temp")"

						remove=$(rm -f -- "$temp" 2>&1) || {
							echo
							echo
							print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
							echo
							_error "Failed to remove temporary file: $(_color M "$temp")"
						}

						echo

						continue
					}

					print -r -- "$(_color B "($step_count/$total_steps):") Removed existing cover (if any) from temporary file: $(_color M "$temp")"
					(( step_count++ ))
					echo

					output=$(metaflac --import-picture-from="$cover" -- "$temp" 2>&1) || {
						echo
						print -r -- "${output:-(No error output from command(s): $(_color M "metaflac"))}"
						echo
						_error "Failed to add cover $(_color M "$cover") to temporary file: $(_color M "$temp")"

						remove=$(rm -f -- "$temp" 2>&1) || {
							echo
							echo
							print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
							echo
							_error "Failed to remove temporary file: $(_color M "$temp")"
						}

						echo

						continue
					}

					print -r -- "$(_color B "($step_count/$total_steps):") Added cover $(_color M "$cover") to temporary file: $(_color M "$temp")"
					(( step_count++ ))
				}

				echo

				output=$(metaflac --remove --block-type=PADDING --dont-use-padding -- "$temp" 2>&1) || {
					echo
					print -r -- "${output:-(No error output from command(s): $(_color M "metaflac"))}"
					echo
					_error "Failed to remove padding from temporary file: $(_color M "$temp")"

					remove=$(rm -f -- "$temp" 2>&1) || {
						echo
						echo
						print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
						echo
						_error "Failed to remove temporary file: $(_color M "$temp")"
					}

					echo

					continue
				}

				print -r -- "$(_color B "($step_count/$total_steps):") Removed padding (if any) from temporary file: $(_color M "$temp")"
				(( step_count++ ))
				echo

				move=$(mv -f -- "$temp" "$current_file" 2>&1) || {
					echo
					print -r -- "${move:-(No error output from command(s): $(_color M "mv"))}"
					echo
					_error "Failed to replace original file $(_color M "$current_file") with updated temporary file: $(_color M "$temp")"

					remove=$(rm -f -- "$temp" 2>&1) || {
						echo
						echo
						print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
						echo
						_error "Failed to remove temporary file: $(_color M "$temp")"
					}

					echo

					continue
				}

				print -r -- "$(_color B "($step_count/$total_steps):") Replaced original file $(_color M "$current_file") with updated temporary file: $(_color M "$temp")"
				echo
				_success "Updated file: $(_color M "$current_file")"
				echo
			done
			;;

		convert)
			local format
			local output_dir

			while (( $#args )); do
				case "${args[1]}" in
					-format)
						format="${args[2]}"
						;;

					-outputdir|-o)
						output_dir="${args[2]%/}/"
						;;

					*)
						_error "Invalid option: $(_color M "${args[1]}")"
						echo

						return 1
						;;
				esac

				[[ -z "${args[2]}" ]] && {
					_error "Option $(_color M "${args[1]}") requires a value."
					echo

					return 1
				}

				[[ "${args[2]}" == -* ]] && {
					_error "Option $(_color M "${args[1]}") requires a value but got another option: $(_color M "${args[2]}")"
					echo

					return 1
				}

				shift 2 args
			done

			[[ -z "$format" ]] && {
				_error "No format specified."
				echo

				return 1
			}

			[[ -z "$output_dir" || -d "$output_dir" ]] || {
				_error "Output directory not found: $(_color M "$output_dir")"
				echo

				return 1
			}

			case "$format" in
				mp3)
					flac_args=(
						-c:a libmp3lame
						-c:v copy
						-b:a 320k
						-map "0:v?"
					)
					;;

				m4a)
					flac_args=(
						-c:a aac_at
						-c:v copy
						-b:a 320k
						-map "0:v?"
					)
					;;

				wav16)
					flac_args=(-c:a pcm_s16le)
					;;

				wav24)
					flac_args=(-c:a pcm_s24le)
					;;

				*)
					_error "Invalid audio format: $(_color M "$format")"
					echo

					return 1
					;;
			esac

			flac_args+=(
				-map 0:a
				-map_metadata 0
			)

			local output_file

			for current_file in "${files[@]}"; do
				echo
				_heading "$current_file"
				echo
				output_file="$output_dir${current_file:t:r}.${format[1,3]}"

				[[ -f "$output_file" ]] && {
					_warning "Output file $(_color M "$output_file") already exists. Skipped conversion."
					echo

					continue
				}

				output=$(ffmpeg -i "$current_file" -hide_banner "${flac_args[@]}" -- "$output_file" 2>&1) || {
					print -r -- "${output:-(No error output from command(s): $(_color M "ffmpeg"))}"
					echo
					_error "Failed to convert file: $(_color M "$current_file")"

					remove=$(rm -f -- "$output_file" 2>&1) || {
						echo
						echo
						print -r -- "${remove:-(No error output from command(s): $(_color M "rm"))}"
						echo
						_error "Failed to remove incomplete output file: $(_color M "$output_file")"
					}

					echo

					continue
				}

				print -r -- "$output"
				echo
				_success "Converted file $(_color M "$current_file") to $(_color M "$format") format as: $(_color M "$output_file")"
				echo
			done
			;;
	esac

	echo
}

_vscode_open_all() {
	setopt local_options extended_glob no_case_glob

	echo

	local dir="${1:-.}"

	[[ -d "$dir" ]] || {
		_error "Directory not found: $(_color M "$dir")"
		echo

		return 1
	}

	local file
	local output
	local failure_count
	local success_count

	for file in "$dir"/(^(node_modules|vendor)/)#(.bash_aliases|zshrc|*.(cjs|conf|css|html|js|json|jsonc|md|mjs|php|txt|xml|yml))(.DN); do
		output=$(open -a "Visual Studio Code" -- "$file" 2>&1) || {
			echo
			print -r -- "${output:-(No error output from command(s): $(_color M "open"))}"
			echo
			_error "Failed to open file: $(_color M "$file")"
			echo
			(( failure_count++ ))

			continue
		}

		(( success_count++ ))
	done

	(( success_count || failure_count )) || {
		_error "No applicable files found in directory: $(_color M "$dir")"
		echo

		return 1
	}

	local -a status_words=("files" "file")
	local failure_word="${status_words[(failure_count == 1) + 1]}"
	local success_word="${status_words[(success_count == 1) + 1]}"

	(( failure_count )) && {
		echo
		(( success_count )) && _warning "Failed to open $failure_count $failure_word. $success_count $success_word opened successfully." || _error "Failed to open $failure_count $failure_word."
		echo
		echo

		return 1
	}

	_success "Opened $success_count $success_word in Visual Studio Code."
	echo
}
