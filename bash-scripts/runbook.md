# Write a script
1. Write the script. 
	- Access arguments (by position) with ${arg-ordinal}. 
		- NB: $0 is reserved for the name of the script, so arguments begin at $1.
	- Access *the number of arguments* with the special variable '$#'.
	- 'exit 2' to exit with an error.
	- 'echo {text}' to print output.
2. (Optional) Grant the script 'execute' permissions. If you don't do this, you have to run the script via ```bash <script-name>.sh```.
	- ```chmod u+x <script-name>.sh```
		- The target is 'u' (the user who owns it), 'g' (other users in the file's group), or 'a' (all users).
		- The operation is '+' (add), '-' (remove), or '=' (set equal to).
		- The permission is 'r' (read), 'w' (write), or 'x' (execute).
	- Check the script's permissions with ```ls -l```.
		- '-l' for 'long,' displaying file details (including file permissions).
		- NB: recall that 'ls' is - for terminal use - a visually engaging alternative to 'dir'.
3. Execute the script.
	- ```./<script-name>.sh``` or ```bash <script-name>.sh```
	- To execute with './', you first have to make the script executable - and then, evidently, use './' to tell the shell to execute it.
		- NB: strictly speaking, the first line of such a script should be a shebang - an interpreter directive - instructing the shell which interpreter to use (e.g. Bash, Python, Node.js, etc.). Like: ```#!/bin/bash```, a '#!' usually followed by an absolute path.
			- One notable exception: ```#!/usr/bin/env python3```. The /user/bin/env <binary-name> format finds the indicated interpreter by using the env command to look in $PATH.
			- NB: experience suggests that if no shebang is supplied, bash is used.
	- 'bash <script-name>.sh' 
		- NB: by calling the interpreter directly, you elide the need for executable permissions (or a shebang line).
