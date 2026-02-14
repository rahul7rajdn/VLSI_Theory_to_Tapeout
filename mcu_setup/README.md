# MCU Setup

The microcontroller used in this lab is the **Raspberry Pi**, available as the Pi5 or Pi4 with either 4 GB or 8 GB of RAM.

**Prerequisites:**
1.  **Raspberry Pi 4 (Model B) or Raspberry Pi 5**
2.  **Power supply**: For Pi 5 make sure you have a USB-C Power Delivery (PD) supply (at least 27W)
3.  **microSD card** (at least 32 GB)

## Part 1: OS Installation

> **Note:** This procedure only needs to be completed **once per MCU**. If the operating system is already installed, skip to **Part 2: SSH Configuration**.

1.  **Download Imager:** Download and install the [Raspberry Pi Imager](https://www.raspberrypi.com/software/).
    <p align="center">
      <img src="./imgs/mcu_init.png" alt="RPi Imager Start" width="80%"/>
    </p>

2.  **Select Device:** Click **CHOOSE DEVICE**, select **Raspberry Pi 4 or 5** depending on your device, then click **NEXT**. Note: this example uses a Pi 5.
    <p align="center">
      <img src="./imgs/mcu_rpi5.png" alt="Select Device" width="80%"/>
    </p>

3.  **Select OS:** Click **CHOOSE OS** -> **Raspberry Pi OS (Other)** -> **Raspberry Pi OS Lite (64-bit)**. If you intend to use Raspberry Pi Desktop select the regular Pi OS (64-bit) version instead.
    Click **NEXT**.
    <p align="center">
      <img src="./imgs/mcu_choose_os1.png" alt="OS Selection 1" width="80%"/>
      <img src="./imgs/mcu_choose_os2.png" alt="OS Selection 2" width="80%"/>
    </p>

4.  **Select Storage:** Insert your microSD card, select your card, and click **NEXT**.
    <p align="center">
      <img src="./imgs/mcu_storage.png" alt="Storage Selection" width="80%"/>
    </p>

5.  **OS Customisation:**

    * **Hostname:** Set to your **group number** (e.g., `group01`).
        <p align="center"><img src="./imgs/mcu_hostname.png" alt="Hostname" width="80%"/></p>

    * **Locale:** Set the correct **Time Zone** and **Keyboard Layout** (usually "us").
        <p align="center"><img src="./imgs/mcu_localisation.png" alt="Locale" width="80%"/></p>

    * **Username & Password:** Set your username to your **group name** and type a password of your choice.
        <p align="center"><img src="./imgs/mcu_login.png" alt="Login" width="80%"/></p>

    * **Wireless LAN:** (Optional) Enter the SSID and Password if you wish to configure Wi-Fi now.
        <p align="center"><img src="./imgs/mcu_wifi_setup.png" alt="WiFi" width="80%"/></p>

    * **Services:** Enable SSH and select **Use password authentication**.
        <p align="center"><img src="./imgs/mcu_enable_ssh.png" alt="SSH" width="80%"/></p>

    * **RPi Connect:** You do **not** need to enable Raspberry Pi Connect.
        <p align="center"><img src="./imgs/mcu_rpi_connect.png" alt="Connect" width="80%"/></p>

6.  **Write Image:** Click **YES** to apply settings, then **YES** to confirm erasing the drive.
    > **Warning:** Ensure the correct SD card is selected. This process will permanently erase data on the target drive.
    <p align="center">
      <img src="./imgs/mcu_os_write1.png" alt="Write Confirm 1" width="80%"/>
      <img src="./imgs/mcu_os_write2.png" alt="Write Confirm 2" width="80%"/>
    </p>

7.  **Finalize:** Wait for the writing and verification process to complete. Click **FINISH** when prompted.
    <p align="center">
      <img src="./imgs/mcu_os_write_complete.png" alt="Complete" width="80%"/>
    </p>

8.  **Boot:** Insert the microSD card into the Raspberry Pi, connect the Ethernet cable, and plug in the power supply (a status LED will turn on).

## Part 2: SSH Configuration

You can interface with the Raspberry Pi using three methods. We recommend setting up **Wired SSH** first.

### Method 1: Peripherals (Direct Connection)
*Use this method if Wired SSH fails and you have access to a monitor, micro-HDMI cable, and keyboard.*

1.  Connect the monitor and keyboard to the running Raspberry Pi.
2.  Log in using the credentials created during OS setup.
3.  Retrieve the IP address by running:
    ```bash
    ifconfig
    ```
### Method 2: Wired SSH (Highly Recommended)

#### 2-A. Windows Setup: Direct Ethernet Connection

1. Connect the MCU directly to your computer via Ethernet or a USB-to-Ethernet adapter.
>**Note**: This process might differ if you are connected to any other network via Ethernet during this process.

2. **Windows 11: Enable Network Discovery:**
  * Open **Settings** → **Network & internet** → **Advanced network settings** → **Advanced sharing settings**.
  * Under **Private network**, turn on **Network discovery** (and **File and printer sharing** if prompted).
<p align="center">
<img src="./imgs/network_discovery.png" alt="Complete" width="80%"/>
</p>


3. **Internet Connection Sharing (ICS)**
* Press **Win + R**, type `ncpa.cpl`, and press **Enter** to open **Network Connections**.
* Right-click your active **Wi-Fi** adapter OR **Ethernet** adapter connected to the Internet → **Properties** → **Sharing** tab.
* Check **“Allow other network users to connect through this computer’s Internet connection”** and select the **Ethernet** adapter connected to the Pi.

<p align="center">
<img src="./imgs/network_ics.png" alt="Complete" width="80%"/>
</p>

4.  **SSH into MCU:**
    Open your terminal (PowerShell on Windows) and run:
    ```bash
    ssh username@hostname.local
    # Example: ssh group01@group01.local
    ```
<p align="center">
<img src="./imgs/mcu_ssh.png" alt="Complete" width="80%"/>
</p>

> **Note:** At this point, the MCU is connected to your PC over Ethernet and is accessing the internet through Internet Connection Sharing (ICS).

5. **(Optional, but highly recommended) SSH into MCU through VS Code:**
    * Open VS Code and install the "Remote - SSH" extension if not already installed.
    * Press `F1`, type `Remote-SSH: Connect to Host...`, and enter:
``` bash
username@hostname
# Example: group01@group01.local
```
<p align="center">
<img src="./imgs/vscode_login.png" alt="Complete" width="80%"/>
</p>

   * Provide the username and password when prompted.
   * Once connected, you can open a terminal in VS Code to interact with the MCU.
  > **Note:** When connecting for the first time, it may take a while to set up VS Code server on the MCU.

6.  **Post-Login Configuration:**
    Once logged in, configure the regulatory domain:
    ```bash
    sudo raspi-config
    ```
    * Navigate to: `5 Localisation Options` -> `L4 WLAN Country` -> `US United States` -> `OK`.

>If connection fails, verify the ICS settings in Step 1.

---

#### 2-B: MacOS Setup: Direct Ethernet Connection

1. Connect the MCU directly to your computer via Ethernet or a USB-to-Ethernet adapter.

2. **Enable Network Sharing:**
    1. Open **System Settings** -> **General** -> **Sharing**
    <p align="center">
    <img src="./imgs/sharing_macos.png" alt="Settings MacOS" width="80%"/>
    </p>
     
    2. Open the Internet Sharing configuration by clicking on the "i" next to **Internet Sharing**
    <p align="center">
    <img src="./imgs/sharing_opt_macos.png" alt="Sharing MacOS" width="60%"/>
    </p>
    
    3. Select a network to share your connection from (typically Wi-Fi if you are connected to eduroam through Wi-Fi). Next you will need to identify the device corresponding to the Raspberry Pi connected through the Ethernet adapter (this is probably device-to-deivce specific). Lastly toggle Internet Sharing to On.
     <p align="center">
    <img src="./imgs/sharing_conf_macos.png" alt="Sharing Conf MacOS" width="69%"/>
    </p>

3. **SSH into MCU:**
    * Open your Terminal of choice and run:
    ```bash
    ssh username@hostname.local
    # Example: group01@group01.local
    ```
    <p align="center">
    <img src="./imgs/ssh_good_macos.png" alt="Complete" width="80%"/>
    </p>

4. **(Optional, but highly recommended) SSH into MCU through VS Code:**
    * Open VS Code and install the "Remote - SSH" extension if not already installed.
    * Press `F1`, type `Remote-SSH: Connect to Host...`, and enter:
``` bash
username@hostname
# Example: group01@group01.local
```
<p align="center">
<img src="./imgs/vscode_login.png" alt="Complete" width="80%"/>
</p>

   * Provide the username and password when prompted.
   * Once connected, you can open a terminal in VS Code to interact with the MCU.
  > **Note:** When connecting for the first time, it may take a while to set up VS Code server on the MCU.

5.  **Post-Login Configuration:**
    Once logged in, configure the regulatory domain:
    ```bash
    sudo raspi-config
    ```
    * Navigate to: `5 Localisation Options` -> `L4 WLAN Country` -> `US United States` -> `OK`.

>If connection fails, verify the Internet Sharing settings in Step 2.3 and retry. You can try pinging your device 

---

#### 2-C. Over Network (ECE Campus Network) (Not Recommended)
To connect via the building network, the MCU must be registered with the ECE Computer Support Group. Please note that this process can take multiple days. Plan accordingly.

1.  **Register Device:**
    * Locate the MAC address written on the Raspberry Pi box.
    * Complete the form at [Network Registration/IP](https://help.ece.gatech.edu/forms/ip).
    <p align="center">
      <img src="./imgs/ip_p1.png" alt="Registration Form Part 1" width="49%"/>
      <img src="./imgs/ip_p2.png" alt="Registration Form Part 2" width="49%"/>
    </p>

2.  **Connect & SSH:**
    * Wait for the confirmation email.
    * Connect the MCU to an active Ethernet port in **Klaus** or **Van Leer**.
    * Run the SSH command from your laptop (connected to the same network):
        ```bash
        ssh username@hostname
        # Example: ssh group01@group01.local
        ```

3.  **Post-Login Configuration:**
    Perform the standard region setup:
    ```bash
    sudo raspi-config
    ```
    * Navigate to: `5 Localisation Options` -> `L4 WLAN Country` -> `US United States` -> `OK`.

---

### Method 3: Wireless SSH (Not Supported)
**Currently under revision.**

Further testing and documentation is required. If you are able to SSH into your raspberry Pi directly through a wireless network (no Ethernet needed) please let your TA know.

---
## Suggestions / Known Issues

### 1. Passwordless SSH (Recommended)

To avoid entering the password every time, you can set up SSH keys for passwordless login.
1.  **Generate SSH Key Pair:**
    Open your terminal and run:
    ```bash
    ssh-keygen
    ```
    This creates:
    `~/.ssh/id_rsa.pub` (public key)

2. **Copy Public Key to MCU:**
    * You can use the ssh-copy-id command or manually ssh into your Raspberry Pi and copy your public key into the corresponding authorized_keys file.
    ```bash
    ssh-copy-id username@hostname
    # Example: ssh-copy-id group01@group01.local
    ```

    For Windows11, use the following command to copy the public key:
    ```bash
    type $env:USERPROFILE\.ssh\id_rsa.pub | ssh username@hostname "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
    # Example: type $env:USERPROFILE\.ssh\id_rsa.pub | ssh group01@group01.local "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
    ```

### 2. Stable Direct Ethernet Connection

**Problem:** If your Raspberry Pi (4 or 5) is connected directly via Ethernet and disconnects frequently, it is likely experiencing a "DHCP Timeout Loop." This happens when the device keeps searching for a router that isn't there, fails, and resets the interface.

**Solution:** Configure the Ethernet interface to **Link-Local**. This forces the MCU to self-assign an address (in the `169.254.x.x` range) and stabilizes the connection immediately.

**Steps:**

1. **Access the MCU**
   Open your terminal and SSH into the device.
   ```bash
   ssh username@hostname.local
   # Example: ssh group01@group01.local
    ```
2. **Identify the Connection**
   Check the current Ethernet interface connection name (usually `Wired connection 1`).
   ```bash
   nmcli connection show
   ```

   <p align="center">
   <img src="./imgs/mcu_connection_check.png" alt="NMCLI Connection List Output" width="100%"/>
   </p>

3. **Configure Link-Local**
   Edit the settings to stop the device from hunting for a DHCP server. Replace `"Wired connection 1"` with the actual name found in the previous step.
   ```bash
   sudo nmcli c m "Wired connection 1" ipv4.method link-local
   ```

4. **Apply Changes (Critical)**
   The settings will not take effect until you reload the connection.
   ```bash
   sudo nmcli c up "Wired connection 1"
   ```

5. **Verification**
   Check that the interface is up and has an IP address starting with `169.254...`.
   ```bash
   ip -4 a
   ```

### 3. Lost Internet Connection on MCU after Wifi Setup

**Problem:** After configuring WiFi on the MCU, you may lose internet access on the WiFi or Ethernet interface.

**Cause:** When WiFi is used, the MAC address of the WiFi interface takes precedence over the Ethernet interface for routing internet traffic.

**Solution:** Go to LAWN portal and register the WiFi MAC address of the MCU.

1. **Get WiFi MAC Address**
   ```bash
   nmcli device show wlan0 | grep HWADDR
   ```

2. **Register on LAWN**
    * Visit [portal.lawn.gatech.edu](https://portal.lawn.gatech.edu).
    * Go to **Registration** and enter the WiFi MAC address.
    * Select "Long-term" or "24 hour" registration.

    <p align="center">
   <img src="./imgs/LAWN.png" alt="LAWN" width="100%"/>
   </p>

### Useful Commands

Check out this document for a list of [useful commands](./commands.md)

### Other Issues

If you run into any issues and manage to find a suitable solution, please submit a pull request describing the problem alongside the solution (preferably step-by-step).
