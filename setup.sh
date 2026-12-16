#!/usr/bin/env bash

docker compose up -d

sudo chown -R $USER:$USER downtify_data
sudo chown -R $USER:$USER navi_data
sudo chown -R $USER:$USER slskd
sudo chown -R :$USER pgdata

docker compose restart

read -p "Do you want to setup slskd ? [y/N]" c_slskd
if [[ ${c_slskd:-N} =~ [yY] ]]; then
  exit 0
fi

printf "Enter details for slskd WebUI"
read -p "Username : " slskd_web_username
read -p "Password : " slskd_web_password
read -p "Retype Password : " slskd_web_password

if [[ "$slskd_web_password" = "${slskd_web_password1}" ]]; then
  echo -e "Password Doesnt match"
  exit 1
fi

printf "Do you want to generate API key for your user ?"
read -p "Do you want to generate API key for your user ? [y/N] " ${c_api}:=N}
if [[ $c_api =~ [yY] ]]; then
  slskd_user_apikey=$(openssl rand -base64 48)
  if [[ ${slskd_user_apikey:-not_set} = "not_set" ]]; then
    printf "Could not generate API key"
  else
    echo "$slskd_user_apikey" >API_KEY
  fi
fi

printf "Enter details for Soulseek Network [Try to create a unique username] "
read -p "Username : " soulseek_username ###
read -p "Password : " soulseek_password
read -p "Retype Password : " soulseek_password1

if [[ "${soulseek_password}" = "${soulseek_password1}" ]]; then
  echo -e "Password Doesnt match"
  exit 1
fi

sed -i "s/slskd_web_username/${slskd_username}/" slskd/slskd.yml
sed -i "s/slskd_web_password/${slskd_password}/" slsdk/slskd.yml

escaped_key=$(printf '%s' "$slskd_user_apikey" | sed 's/[\/&|\\]/\\&/g')
sed -i "s|slskd_user_apikey|'${escaped_key}'|" slskd/slskd.yml

sed -i "s/soulseek_username/${soulseek_username}/" slskd/slskd.yml
sed -i "s/soulseek_password/${soulseek_password}/" slskd/slskd.yml
