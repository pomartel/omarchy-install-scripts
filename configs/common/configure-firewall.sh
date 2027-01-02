# LocalSend uses TCP/UDP port 53317 for local discovery and file transfers.
sudo ufw --force delete allow 53317/udp
sudo ufw --force delete allow 53317/tcp
