#!/bin/bash
export LC_ALL=C.UTF-8
s=$1
(( ${#s} > 43 )) && printf '%s...' "${s:0:40}" || printf '%s' "$s"
