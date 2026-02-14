# Tutorial 0

This tutorial covers accessing the GT ECE machines remotely, basic linux commands, and the tools necessary to succeed in class.

## Tutorial Objectives

We recommend for you to do the following actions as you go through the tutorial:

1. Setup Remote Access to GT ECE Linux Computers
2. Review Common Useful Unix Commands
3. Review Editors
4. Review GIT
5. Review Shell Scripts and Aliases
6. Review Common Directory Layout

## 0. Setup remote access to GT ECE machine

### VPN Setup
A VPN connection is required to remotely access the GT ECE machines.
- OIT recommands [GlobalProtect VPN](https://gatech.service-now.com/home?id=kb_article_view&sysparm_article=KB0026837). Navigate to the "Related Knowledge Base Articles" section and find the GlobalProtect Client for your OS. 
- Follow the instructions lsited to download, install, and connect to the GT VPN

### X-Windows Emulation
X-Windows Emulation allows remote Linux GUI applications to be displayed in the Windows environment.
- ECE recommands [FastX](https://help.ece.gatech.edu/windows/x-windows). Follow OIT's link to download and install the FastX3 Client for your OS. (Mac users - drag the .dmg file into Applications once downloaded)
- You may use any method of your choice to access the server (VSCode, MobaXterm, etc.), but ECE Help will not guarantee support.
- Start FastX and click the plus icon.
- <img src="img/fastx_plus.png" width="600">
- Enter `ece-linlabsrv01.ece.gatech.edu` as host, your GT login username, and a self defined name for the connection
- <img src="img/fastx_info.png" width="600">
- Double click the connection and enter the GT login password
- <img src="img/fastx_password.png" width="600">
- Click the plus icon, select xterm and click ok
- <img src="img/fastx_term_select.png" width="600">
- You should now see the following terminal:
- <img src="img/fastx_xterm.png" width="600">
- Congrats! You have successfully setup remote access to GT ECE machine.

### SSH Access
An alternative way of connecting to the GT ECE server is through the use of SSH. We will be using the same host and GT login username as before.

On your terminal:

```bash
ssh your_username@ece-linlabsrv01.ece.gatech.edu

```
> **Note:** If it's your first time connecting to this server it will prompt you to add the host to it's list of known trusted hosts. Enter "yes" to the prompt.

You will be prompted to enter your GT password.

After entering your password, you will be greeted with your student root directory and have now successfully connected to the ECE linux server through SSH.

## 0.5 SSH Key Setup for GT ECE Server and GT GitHub

Passwordless SSH will save you countless hours. In order to get it working we need to tell the ECE server that we are trusted, and the only way we can do this without putting in a password every time (very time-wasting in the long run) is through having an SSH key pair. The same principle can be applied to accessing GitHub, where you won't need to enter your password every time for push/pull.

### Setting up SSH Key Access from Your Computer to ECE Server

#### Step 1: Generate SSH Key Pair

In PowerShell, Command Prompt, or Terminal (no need for admin privileges), run the following command:

```bash
ssh-keygen -t ed25519 -C "your-email@example.com"
```

> **Note:** `ed25519` is the type of SSH key, which is more secure than the previous RSA standard.

#### Step 2: Choose Key Location

When prompted, you'll be asked where you want to save the key. **Pressing Enter will save it to the default location.**

<img src="img/ssh_keygen.png" width="600">

#### Step 3: Set Passphrase (Optional)

You can add a passphrase if you would like, which will require you to enter a passphrase every time you start a new session. To skip, simply press enter to continue.

#### Step 4: Locate Your Key Files

When you navigate to the file location, you'll see a pair of keys is generated:

- The file ending with `.pub` is the **public key** - this is what you'll share with the ECE server
- The file without an extension is your **private key** - keep this secure!

<img alt="ssh authorized keys" src="img/ssh_authorized_keys.png" width="300">

#### Step 5: Copy Public Key to ECE Server

1. **Copy your public key:** The public key will be a single line of text. Copy the entire contents (your computer might think it's a Microsoft Publisher file - if so, open with Notepad).
2. **Add to ECE server:**

   - SSH into the ECE server and navigate to your student directory
   - Find the `.ssh` folder
   - Open the file called `authorized_keys`
   - Paste your public key into this file

Next time you SSH make sure to provide the private key that matches the public key in the server's list of `authorized_keys`:

```bash
ssh -i private_key your_username@ece-linlabsrv01.ece.gatech.edu
```

#### Step 6: Add ECE Server to SSH Config

On your personal computer, under the ssh directory (.ssh) open the `config` file (create one if it doesn't exist). Add the following lines to the file:

```config
Host your_server_alias
  HostName ece-linlabsrv01.ece.gatech.edu
  User your_username
  IdentityFile ~/.ssh/your_private_key
```

> **Note:** Make sure you are modifying `.ssh/config` on your **personal** machine. It should **NOT** be in the ECE server.

Make sure to replace all neccesary lines with the correct information. Use an absolute path for your ssh private key.

If everything is configured correctly, you should now be able to ssh into the ECE server by simply using the following command (no prompt for password):

```bash
ssh your_server_alias
```

### Setting up SSH Access to GitHub from ECE Server

Since you'll most likely connect to GitHub through the ECE server for ECE 4804, GitHub needs to know the **server's** SSH key rather than your computer's key.

#### Step 1: Generate SSH Key on the Server

In your student root directory on the ECE server, run:

```bash
ssh-keygen -t ed25519 -C "your-email@example.com"
```

> **Note:** Set a passphrase if you want, but know that you'll have to type this more or less every time you want to push to GitHub.

#### Step 2: Locate the Server's Public Key

In the same `.ssh` location where you added your computer's public key to `authorized_keys`, you'll find the new SSH key pair (assuming you chose the default location). **Copy the public key.**

#### Step 3: Add Key to GitHub

1. Go to your **GitHub Settings**
2. Under "Access," find **"SSH and GPG keys"** settings

<img alt="github ssh setting" src="img/github_ssh_setting.png" width="250">

3. Click the **"New SSH Key"** button (top right)
4. Fill out the form:
   - **Title:** Give it a descriptive name (e.g., "ECE Server Key")
   - **Key type:** Choose "Authentication Key"
   - **Key:** Paste the public key you generated on the server
5. Click **"Add SSH key"**

> **Note:** When you get the link to a repository for cloning, choose the SSH option. Most of the time, it is defaulted to HTTPS.

**Voilà!** You now have (believe it or not) saved a significant amount of time for future Git operations!

## 1. Unix Commands
The main OS the tools are run on is Unix, thus familiarizing yourself with common Unix commands are important. The better you get with Unix commands in both vocabulary and usage, the more productive you'll be with work. If you're doing anything that looks repetitive, stop and look around - there's usually a way to automate things or do them in a much more scalable fashion.

[Linux Commands Cheat Sheet](https://linuxconfig.org/linux-commands-cheat-sheet)

### Must Know Commands

| Command | Description |
| ----------- | ----------- |
| ls | List all the files in a directory |
| cd <dir> | Change directory to some other location ( ~ = Home Directory / . = Current Directory / .. = Back One Directory / - = Previous Directory |
| pwd | Show the present working directory |
| mkdir <dir_name> | Create a new directory |
| mv <file_to_move> <destination_path> | Move or rename a file or directory |
| cp <file_to_copy> <copied_file_name> | Copy a file or directory |
| \<command1> \| \<command2> | To connect the STDOUT of command2 to the STDIN of command1, commonly known as a pipe. e.g. ls \| grep file.txt will find and list every file named file.txt | 
| \<command> & | Run \<command> in the background so you can still use the shell. |
| ps | Report the current processes/programs run by the user |
| top | Report table of operations. List memory, cpu resources and which process is consuming what|
| ln -s | A soft link is a **very** valuable way to mirror a single file to multiple locations so the files look local to their host directories, but any time you update one link/image, it effectively updates the source, and thus all links see the update. Very powerful and dangerous|
| chmod g+s . | All new files and subdirectories created within the current directory inherit the group ID of the directory | 
| chmod xxx [-R] | To change the access permissions and the special mode flags. **xxx** is the permissions in the numerical format. **-R** recursively changes the file in subdirectories. | 

   
### Professor's Favorite Commands
| Command | Description |
| ----------- | ----------- |
| ctl+a | Move coursor to the beginning of the line |
| ctl+e | Move cursor to the end of the line |
| cd - |  Go to the previous directory you went to before the current working directory (return to prev. dir)|
| !<prefix_of_the_last_command> | Try typing "history" at the prompt. Then try !h - it runs the last command with a matching prefix |
| find [-maxdepth n] -name <filename> | Find a file matching <filename> , optional control of depth level for search in dir.
| pushd | Like cd, but smarter. It pushes the current directory onto a stack before going to the target dir. Use popd to pop stack |
| tree  | Lists all lower directories and files from the current directory in a tree format |
   
### TA's Favorite Commands
| Command | Description |
| ----------- | ----------- |
| ls -la | List all the files including hidden files in detail |
| grep --color -rn . -e "<string_to_search>" | search for a string in the directory recursively |
| cat <filename> | Prints the chosen file into the console. Useful for quickly viewing details of small files |
| ctl+c | Stops the currently running operation, or clears the command line |
| code & | Opens Visual Studio Code from the terminal (Evren's preferred way of coding) |

### Dangerous Commands
| Command | Description |
| ----------- | ----------- |
| rm -rf | Removes everything in the current directory |
   
## 2. Editors
   
<img src="img/vim.png" width="600">
   
[fig ref](https://www.bitcoininsider.org/article/54861/enhance-your-ide-vim)
   
The Headache in learning a good editor can be significant (especially for something like vim that is super frustrating for beginners), but if you can pull through it, it pays off in spades. Mastery of any of the editors below will vastly improve the speed at which you can write and edit, saving important time later on. This class is totally open to any of the following editors:

- vim 
- gvim
- emacs
- sublime
- vscode
- anything else that is rich and powerful, and does **not** involve clicking around

In particular, we highly recommend using VSCode with the Remote SSH plugin. It will make your life a lot easier when working on class assignments that requires writing code (verilog or any other language) and accessing tools in the ECE server.

> **Big Plus:** Passwordless SSH works flawlessly with VSCode's Remote SSH plugin

<!-- ## 4. Pointer to the most basic Makefile tutorial we can get our hands on. I'm sure *someone* must have built one for their class that we can steal from (with permission, of course) -->
## 2.5 Makefiles

Makefiles are a powerful way to run a series of instructions or console commands without having to go one-by-one each time. They work similarly to shell scripts, but you can choose from many different series of commands from a Makefile instead of a single, unchanging series. Think of it as a way to combine multiple shell scripts/variables into one file. Makefiles are used heavily in this class, so it is strongly suggested to get familiar with them early as they will be integral parts of future tutorials. [Here is an intuitive Makefile tutorial](https://makefiletutorial.com/) to browse through in the coming weeks.

## 3. Git
   
Git is an open source distributed version control system. [GT has licensed GitHub Enterprise](https://github.gatech.edu/) and offers the service for use in research, instruction and administrative projects. Most tutorials, assignments, and projects in this class will be delivered through GitHub. 
   
For more git commands, here's the [git cheat sheet](https://training.github.com/downloads/github-git-cheat-sheet.pdf)
   
Lets begin by cloning this repository to your home directory.
   
- Connect to a GT ECE Machine following the steps listed in chapter 0
   
- Open the terminal   
   
- Go to the home directory
   ```
   cd ~
   ```
- Clone the repository
   - HTTPS: Since we are using GT GitHub Enterprise, you will need to enter your GT login username and password
  ```
   git clone https://github.gatech.edu/ECE-4804-F22/tutorial_0.git
  ```
   - SSH: If you followed the passwordless GitHub setup from chapter 0.5 then use the SSH cloning option
   ```
   git clone git@github.gatech.edu:ECE-4804-F22/tutorial_0.git
   ```

## 4. Sourcing Shell Scripts for Tool Setup
   
To operate the tools correctly, we have to source the setup scripts. Failure to source these scripts will result in an inability to call these tools from terminal. Follow the instructions below to setup these scripts correctly. 
   
- If you followed the steps in chapter 3, you should be in your home directory after cloning the tutorial 0 repository.
   
- Check if `.my-cshrc` and `.bash_profile` exists in the home directory (these are hidden files)
   
   ```
   ls -la
   ```
   
   - If these scripts do not exist, simply copy the scripts from the downloaded repository to the home directory
   
      ```
      cp ~/tutorial_0/shell_scripts/.bash_profile ~
      cp ~/tutorial_0/shell_scripts/.my-cshrc ~
      ```
   
   - If those scripts do exist, append the lines in `~/tutorial_0/shell_scripts/.my-cshrc` to `~/.my-cshrc` and `~/tutorial_0/shell_scripts/.bash_profile` to `~/.bash_profile` with an editor of your choosing from those in chapter 2
- Source the shell script `~/.bash_profile`. `~/.my-cshrc` will be automatically sourced
  ```
  source ~/.bash_profile 
  ```
- Congrats! You have successfully setup the tools, and all the scripts will be automatically sourced whenever you open the terminal.
   
## 5. Aliases
   
   An alias is a shortcut that refrences a command. It can be used to avoid typing long commands repeatedly or to set the default options on commonly ran commands. We have provided a file with several aliases for commonly used commands in this course.
   
- If you followed the steps in chapter 4 before this chapter, you should be in your home directory. If not, please go to your hown directory.
   
- Check if `.aliases.csh` exists in the home directory (this is also a hidden file)
   
   ```
   ls -la
   ```
   
   - If `.aliases.csh` does not exist, simply copy the `.aliases.csh` from the downloaded repository to the home directory
   
      ```
      cp ~/tutorial_0/shell_scripts/.aliases.csh ~
      ```
   
   - If `.aliases.csh` does exist, append the lines in `~/tutorial_0/shell_scripts/.aliases.csh` to `~/.aliases.csh` with an editor of your choosing from those in chapter 2
   
## 6. Common Directory Structure
   
Here is the directory structure we'll use in future tutorials and assignments. Practice using the linux commands in chapter 1 by creating the directory structure in the terminal, navigating around it, and searching 
for known sub-directories.
   
```bash

|
|--cadence--
|
|--src--|
|       |--Makefiles
|       |--rtl
|       |--syn
|       |--apr
|       |--scripts
|
|--syn--
|
|--apr--
|
|--verif--|
          |--behav--
          |--syn--
          |--apr--
```
   
# Miscellaneous comments, tidbits and questions.
1. Please report any and all bugs (even the most trivial) to the TA. The best way to do this is to use the **Issues** button listed along the top of this repository page. File a "grievance", or a suggestion for improvement of the document (e.g. "It would have really helped me if you had ...."). If you have thoughts on what would have been nice to include in this tutorial to help you be more productive, we're all ears - let us know. We'll include it in our upgrade list for next year.
