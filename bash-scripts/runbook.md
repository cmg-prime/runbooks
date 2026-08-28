# Write a script
1. Write the script. 
	- Access arguments (by position) with ${arg-ordinal}. 
	- Access *the number of arguments* with the special variable '$#'.
	- 'exit 2' to exit with an error.
	- 'echo {text}' to print output.
2. Grant the script 'execute' permissions.
	- ```chmod u+x <script-name>.sh```
		- The target is 'u' (the user who owns it), 'g' (other users in the file's group), or 'a' (all users).
		- The operation is '+' (add), '-' (remove), or '=' (set equal to).
		- The permission is 'r' (read), 'w' (write), or 'x' (execute).
3. Check the script's permissions.
	- ```ls -l```
		- '-l' for 'long,' displaying file details (including file permissions).
		- NB: recall that 'ls' is - for terminal use - a visually engaging alternative to 'dir'.