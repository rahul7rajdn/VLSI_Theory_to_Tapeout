# MCU Setup

There are two models of microcontrollers that we use. You should have gotten one the following two:

- **Raspberry Pi 4 - Model B (4 GB / 8 GB)**
- **Raspberry Pi 5 (8 GB)**

Make sure you know which model you have when creating your Raspberry Pi OS image (MCU OS Setup section).

There are three components that you will need to use the MCU:

- The Raspberry Pi
- Power Supply
- MicroSD Card

## MCU OS Setup

NOTE: This portion only needs to be done once per MCU. If an OS has already been installed recently, the OS Setup step can be skipped. Please proceed to the SSH step.

1. Download the [Raspberry Pi Imager](https://www.raspberrypi.com/software/), and open the _.exe_ file.

<p align="center">
<img src="./imgs/mcu_init.png" alt="" width="700"/>
</p>

1. Click "Choose OS" and select "Raspberry Pi OS (Other). Then, click on **Raspberry Pi OS Lite (32-bit)**.

<p align="center">
<img src="./imgs/mcu_os.png" alt="" width="700"/>
</p>

1. Click the gear icon on the lower right for "Advanced Options." In the pop-up window, set the hostname to your group number, select enable SSH, and set the username and password to your group name. Then click save and close the advanced options. If you cannot see the gear icon, click next, and then options to access the advance options.

<p align="center">
<img src="./imgs/mcu_adv.png" alt="" width="700"/>
</p>

1. Insert the microSD card into your device, click "Choose Storage," and select your microSD card as the target storage.

<p align="center">
<img src="./imgs/mcu_storage.png" alt="" width="700"/>
</p>

1. Click "Write" and "Yes" in the pop-up window.

<p align="center">
<img src="./imgs/mcu_writein.png" alt="" width="700"/>
</p>

1. It will take a while to finish. Once done, a successful message will pop-up.

<p align="center">
<img src="./imgs/mcu_writedone.png" alt="" width="700"/>
</p>

1. Insert the microSD card that is storing the OS into the MCU. Boot the MCU up with the power supply and Ethernet cable connected.

## MCU SSH Setup

There are three methods to interface with the linux on MCU:

1. Connect peripherals (monitor via micro-HDMI, mouse, and keyboard via USB) directly to the MCU.
2. Connect the MCU to Ethernet and ssh to it wired.
3. Connect the MCU to WiFi and SSH to it wirelessly.

We suggest you set up both wired and wireless connections to ensure you can control the MCU in different conditions. To set up method 3, you will need to interface with the MCU using either method 1 or 2. If you don't have the peripherals for method 1 or ethernet cable for method 2, message the TA on teams to schedule a time and place to setup the MCU.

### Method 1 Setup: Peripherals

The materials to use the MCU with peripherals are not provided by the class and will not be supported. However, if you having trouble connecting to the MCU with method 2, reach out to the TA so that they can assist with setting up the MCU using method 1, or if you already have the peripherials needed, follow the steps below.

1. Connect the MCU to a monitor using a micro-HDMI cable and keyboard.

2. Login into the MCU using the previously set username and password.

3. If you are unable to connect using method 2, the ip of the MCU can be found using the following command:

```bash
ifconfig
```

### Method 2 Setup: Wired SSH

Please try direct connection via Ethernet first. If this does not work, contact the TA to recieve the MAC address necessary to go through with connecting over network.

#### Direct Ethernet Connection

Connect the MCU to your computer via the ethernet port or provided usb-to-ethernet port. **Ensure that you are not connected to any other network over ethernet.**

1. Through your laptop or desktop terminal (powershell on windows), SSH to the MCU that is connected to your computer with the following command:

```bash
ssh username@hostname
## For example:
ssh group01@group01.local
```

1. After entering the username and password, you can now interact with the MCU through your machine.

2. Configure the country option with the following command:

```
sudo raspi-config
```

Select `1 System Options` -> `S1 Wireless LAN` -> `US United States` -> `OK`

When you are asked to enter a SSID, instead select "Cancel."

If you run into issues, attempt the following:

1. Ensure that network discovery is enabled on your device. On Windows 10 and 11, this can be done by going to `advanced sharing settings` and turning on network discovery. At this time, I do not have a mac or linux to test with. If it still does not work out of the box, please arrange a time with the TA to debug and attempt to fix the issue and this section will be updated with a solution.
2. Ensure that your internet is being shared to the MCU. On Windows 10 and 11, this can be done by going 'network connections', selecting your wifi/ethernet adapter and clicking on properties, going to the sharing tab, selecting both checkboxes, and picking the ethernet adapter that the pi is connected to.

#### Over Network

To ssh to the MCU, it first has to be on the same network as the machine controlling it. The ECE network is managed by the ECE Computer Support Group, and we have to register the MCU with them to gain wired network access.

1. Go to [Network Registration/IP](https://help.ece.gatech.edu/forms/ip)

2. Fill out the form. Enter your name and email in the empty fields. The MAC address is written on the paper in the Rasberry Pi box.

<p align="center">
<img src="./imgs/ip_p1.png" alt="" width="700"/>
<img src="./imgs/ip_p2.png" alt="" width="700"/>
</p>

1. Once you receive the successful registration email from ECE, connect the MCU to an Ethernet port in the registered building (Klaus or Van Leer)

2. Through your laptop or desktop, SSH to the MCU that is connected to the ECE network with the following command:

```bash
ssh username@hostname
## For example:
ssh group01@group01.local
```

1. After entering the username and password, you can now interact with the MCU through your machine.

2. Configure the country option with the following command:

```
sudo raspi-config
```

Select `1 System Options` -> `S1 Wireless LAN` -> `US United States` -> `OK`

When you are asked to enter a SSID, instead select "Cancel."

### Method 3 Setup: Wireless SSH (Under Revision)

Currently under revision.

<!--

The wifi we want the MCU to connect to is GTothers, not Eduroam.

1. Provide Hunter the wlan0 MAC address (This address is the not the same as the one used in the previous section). You can get it by entering this command on the MCU:

```
ifconfig
```

2. Log in to your Raspberry Pi and elevate to superuser mode. ([ref tutorial](https://inrg.soe.ucsc.edu/howto-connect-raspberry-to-eduroam/))

```
sudo su
```

3. Shutdown networking interfaces (ignore the "... unknown ..." message):

```
ifdown wlan0
```

4. Kill any processes associated with wpa_supplicant:

```
killall wpa_supplicant
```

5. Overwrite file `/etc/wpa_supplicant/wpa_supplicant.conf`

```
vim.tiny /etc/wpa_supplicant/wpa_supplicant.conf
```

with these lines (if `shift+"` gives you `@`, try `shift+@`):

```
ctrl_interface=DIR=/var/run/wpa_supplicant GROUP=netdev
update_config=1
country=US

network={
        ssid="GTother"
        psk="GeorgeP@1927"
        proto=RSN
        key_mgmt=WPA-PSK
        pairwise=CCMP
        auth_alg=OPEN
}
```

6. Run the following command to test the settings you entered above. If successful, you will see the message “Authentication Succeeded” somewhere in the output.

```
wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant.conf
```

7. Now bring the network interfaces back online (ignore the "... unknown ..." message):

```
ifup wlan0
```

8. If no errors were shown in the last step, run the following commands to get network information:

```
ifconfig wlan0
```

9. When Hunter provides you with the fixed IP address assigned to the MCU, reboot the MCU with:

```
reboot
```

If your machine is not wired to the Ethernet, or the Ethernet can be unplugged, perform step 10:

10. Connect your laptop to eduroam

If your machine must be wired to ethernet, perform step 11~14:

11. Connect your laptop to GTother with password: `GeorgeP@1927`

12. Open browser and go to [portal.lawn.gatech.edu](portal.lawn.gatech.edu)

13. Go to tab Registration, and register your laptop with its wifi MAC/physical address. You can find it on a Windows machine through Command Prompt with command:

```
ipconfig/all
```

14. Select 24 hour option or long-term to finish registration.

Now try to ssh:

15. Through your laptop/desktop, ssh to the MCU that is connected to GTother with assigned ip and command:

```bash
ssh username@ip_address_assigned
## For example:
ssh nealson@100.70.31.16
```

16. After entering the password, you can interact with the linux on the MCU through your machine.

-->
