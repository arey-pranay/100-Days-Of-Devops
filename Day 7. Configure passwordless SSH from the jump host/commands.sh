whoami
thor
thor@jump-host ~$ ls -la ~/.ssh
ls: cannot access '/home/thor/.ssh': No such file or directory
thor@jump-host ~$ ssh-keygen -t ed25519 -C "thor@jump-host"
Generating public/private ed25519 key pair.
Enter file in which to save the key (/home/thor/.ssh/id_ed25519): 
Created directory '/home/thor/.ssh'.
Enter passphrase for "/home/thor/.ssh/id_ed25519" (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in /home/thor/.ssh/id_ed25519
Your public key has been saved in /home/thor/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:W8FNEoOw+G9R9fFv+ClVPmjJlpZUvAuroE0imlp/srA thor@jump-host
The key's randomart image is:
+--[ED25519 256]--+
|      .. .+.o o. |
|     . ... * ..+ |
|    . .   + ... +|
|     .   . .o.=+o|
|      . S .  X+o=|
|     . o *  +..+o|
|   oo . O . .. ..|
|  .o+. + . .  .  |
| ..E o+          |
+----[SHA256]-----+
thor@jump-host ~$ ssh-copy-id tony@stapp01
ssh-copy-id steve@stapp02
ssh-copy-id banner@stapp03
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/thor/.ssh/id_ed25519.pub"
The authenticity of host 'stapp01 (10.244.13.16)' can't be established.
ED25519 key fingerprint is SHA256:bIxyjnNh8+atRXawScp2XnfjB7uCdrDBiIuVXsX13LA.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
tony@stapp01's password: 
Permission denied, please try again.
tony@stapp01's password: 

Number of key(s) added: 1

Now try logging into the machine, with: "ssh 'tony@stapp01'"
and check to make sure that only the key(s) you wanted were added.

/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/thor/.ssh/id_ed25519.pub"
The authenticity of host 'stapp02 (10.244.49.23)' can't be established.
ED25519 key fingerprint is SHA256:54O8KxayDS+zbhPsEtCRUDALfbk+TZ2LQNOtUVJzfic.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
steve@stapp02's password: 

Number of key(s) added: 1

Now try logging into the machine, with: "ssh 'steve@stapp02'"
and check to make sure that only the key(s) you wanted were added.

/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/thor/.ssh/id_ed25519.pub"
The authenticity of host 'stapp03 (10.244.189.228)' can't be established.
ED25519 key fingerprint is SHA256:IXgeGQihlTNutkIND9mcvqPQXXu1pF8gAWJSMNO/R4s.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
banner@stapp03's password: 

Number of key(s) added: 1

Now try logging into the machine, with: "ssh 'banner@stapp03'"
and check to make sure that only the key(s) you wanted were added.

thor@jump-host ~$ ssh tony@stapp01
Last failed login: Mon Nov 30 16:12:03 UTC 2026 from 10.244.226.169 on ssh:notty
There was 1 failed login attempt since the last successful login.
[tony@stapp01 ~]$ whomani
-bash: whomani: command not found
[tony@stapp01 ~]$ hostname
stapp01
[tony@stapp01 ~]$ whoami
tony
[tony@stapp01 ~]$ ssh steve@stapp02
The authenticity of host 'stapp02 (10.244.49.23)' can't be established.
ED25519 key fingerprint is SHA256:54O8KxayDS+zbhPsEtCRUDALfbk+TZ2LQNOtUVJzfic.
This key is not known by any other names
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'stapp02' (ED25519) to the list of known hosts.
steve@stapp02's password: 

[tony@stapp01 ~]$ exit
logout
Connection to stapp01 closed.
thor@jump-host ~$ ssh steve@stapp02
[steve@stapp02 ~]$ exit
logout
Connection to stapp02 closed.
thor@jump-host ~$ ssh banner@stapp03
[banner@stapp03 ~]$ exit
logout
Connection to stapp03 closed.
