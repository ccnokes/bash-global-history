# Bash global history

It's annoying how bash history is limited to a single shell session. This makes it so that all bash commands are logged to a single location and adds a function for searching it. This way you're not digging through different shell histories trying to figure out what that command was.

## Install

No fancy install script yet, so just copy and paste what you want to your `.zshrc` file, `source .zshrc` in all your current shells, and you're good to go.

It logs to both a log file and a sqlite file. The sqlite is probably overkill but I did it in case I wanted more robust querying capabilities on more data later.
