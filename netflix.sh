#!/bin/bash
sudo yum update -y
sudo yum upgrade -y
sudo yum install httpd -y
sudo yum install git -y
sudo systemctl start httpd
sudo systemctl enable httpd
cd /var/www/html
sudo git clone https://github.com/gangwarshivam/Netflix-Clone.git
sudo cp -r Netflix-Clone/* .
sudo systemctl restart httpd
sudo rm -rf Netflix-Clone