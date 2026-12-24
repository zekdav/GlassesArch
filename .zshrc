eval "$(starship init zsh)"
alias cpuTemperature="watch -n 1 \"sensors | grep -A 5 'k10temp\|zenpower'; echo ''; ps -eo pid,cmd,%cpu --sort=-%cpu | head -n 15\""
export SSL_CERT_DIR="$HOME/.aspnet/dev-certs/trust:/etc/ssl/certs"
alias cheats="sudo gdb -batch-silent -p \$(pidof cs2) -ex \"call (void*)dlopen(\\"\$PWD/libOsiris.so\\", 2)\" "
alias cheats="sudo gdb -batch-silent -p \$(pidof cs2) -ex \"call (void*)dlopen(\\"\$PWD/libOsiris.so\\", 2)\" "
alias new='dotnet new console && nvim'
export PATH=$PATH:~/.spicetify
