#!/bin/bash

if [ $# -eq 0 ] || [ $# -gt 3 ]; then
	printf "Usage: \ndump [path] [filename_begins_with] - for creating table \"file:modification_date\" \n\nrecover tablefile [path] - for recovery of dates of files\n"
else
	if [[ "$1" =~ "dump" ]]; then
		res=""
		p="${2:-.}"
		g="${3:-}"
		IFS=$'\n'
		for f in $(find "$p" -maxdepth 5 -type f | grep "$g"); do
			#echo "Dumping date of $f"
			tm=$(stat -c "%y" "$f" | cut -c-17 | sed 's/-//g; s/ //g; s/://g')
			res="$res\n${f##*/}:$tm"
		done
		printf "$res\n"
	elif [[ "$1" =~ "recover" ]] && [ $# -ge 2 ] && [ ! -z "$2" ]; then
		tb="${2:-data}"
		p="${3:-.}"
		IFS=$'\n'
		for f in $(find "$p" -maxdepth 5 -type f); do
			data=$(cat "$tb" | grep "${f##*/}")
			if [ ! -z "$data" ]; then
				IFS=':' read -ra arr <<< "$data"
				echo "Found! ${arr[0]} = ${arr[1]}"
				touch -a -m -t "${arr[1]}" "$f"
			else
				echo "timestamp modified not found for $f"
			fi
			# touch -a -m -t $t $f
		done
	else
		echo $($0)
	fi
fi



#tm=$(stat -c "%y" $f | cut -c-17 | sed 's/-//g; s/ //g; s/://g')
