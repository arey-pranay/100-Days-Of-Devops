thor@jump-host ~$ whoami
hostname
python3 --version
pip3 --version
thor
jump-host
Python 3.9.19
pip 21.3.1 from /usr/lib/python3.9/site-packages/pip (python 3.9)
thor@jump-host ~$ sudo pip3 install ansible==4.10.0

thor@jump-host ~$ ansible --version
pip3 show ansible
which ansible
ansible [core 2.11.12] 
  config file = None
  configured module search path = ['/home/thor/.ansible/plugins/modules', '/usr/share/ansible/plugins/modules']
  ansible python module location = /usr/local/lib/python3.9/site-packages/ansible
  ansible collection location = /home/thor/.ansible/collections:/usr/share/ansible/collections
  executable location = /usr/local/bin/ansible
  python version = 3.9.19 (main, Jun 11 2024, 00:00:00) [GCC 11.4.1 20231218 (Red Hat 11.4.1-3)]
  jinja version = 3.1.6
  libyaml = True
  Name: ansible
  Version: 4.10.0
  Summary: Radically simple IT automation
  Home-page: https://ansible.com/
  Author: Ansible, Inc.
  Author-email: info@ansible.com
  License: GPLv3+
  Location: /usr/local/lib/python3.9/site-packages
  Requires: ansible-core
  Required-by: 
/usr/local/bin/ansible
thor@jump-host ~$ exit
