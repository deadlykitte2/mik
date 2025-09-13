# MikroTik Certificate Upload Guide

## The Problem
The error "input does not match any value of certificate" occurs because the MikroTik router needs the OpenVPN certificates to be uploaded and imported BEFORE running the VPN script.

## Solution: Upload Certificates First

### Step 1: Generate Certificates (if not done)
```bash
# On your server
./generate-keys.sh
```

### Step 2: Download Certificate Files
From your server, download these files to your local computer:
- `openvpn-certs/ca.crt`
- `openvpn-certs/client1.crt` 
- `openvpn-certs/client1.key`
- `openvpn-certs/ta.key`

### Step 3: Upload to MikroTik Router

#### Method A: Using Winbox
1. Open Winbox and connect to your router
2. Go to **Files** → **Upload**
3. Upload each file one by one:
   - `ca.crt`
   - `client1.crt`
   - `client1.key`
   - `ta.key`

#### Method B: Using FTP/SCP
```bash
# Using SCP (replace with your router IP)
scp openvpn-certs/ca.crt admin@192.168.1.1:/
scp openvpn-certs/client1.crt admin@192.168.1.1:/
scp openvpn-certs/client1.key admin@192.168.1.1:/
scp openvpn-certs/ta.key admin@192.168.1.1:/
```

### Step 4: Import Certificates
Run this script on your MikroTik router:
```bash
/import mikrotik-certificate-setup.rsc
```

### Step 5: Run Main VPN Script
Now run the main VPN script:
```bash
/import setup-ros6.rsc
```

## Alternative: Manual Certificate Import

If the script doesn't work, import certificates manually:

```bash
# Import each certificate
/certificate import file-name=ca.crt
/certificate import file-name=client1.crt
/certificate import file-name=client1.key
/certificate import file-name=ta.key

# Set certificate names
/certificate set name=ca.crt_0 name=ca
/certificate set name=client1.crt_0 name=client1
/certificate set name=client1.key_0 name=client1

# Verify certificates
/certificate print
```

## Troubleshooting

### Check Certificate Status
```bash
/certificate print detail
```

### Check File Upload
```bash
/file print
```

### Verify Certificate Names
```bash
/certificate print
```

## Common Issues

1. **Files not uploaded**: Make sure all 4 files are uploaded to the router
2. **Wrong file names**: Check that file names match exactly
3. **Certificate not imported**: Run the import commands manually
4. **Wrong certificate name**: Check the certificate names in the VPN script

## Success Indicators

After successful setup, you should see:
- Certificates listed in `/certificate print`
- OpenVPN interface created in `/interface print`
- VPN connection established (check interface status)
