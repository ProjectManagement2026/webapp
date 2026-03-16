#!/bin/sh
#Copyright (C) The openNDS Contributors 2004-2023
#Copyright (C) BlueWave Projects and Services 2015-2024
#Copyright (C) Francesco Servida 2023
#This software is released under the GNU GPL license.
#
# Warning - shebang sh is for compatibliity with busybox ash (eg on OpenWrt)
# This must be changed to bash for use on generic Linux
#

# Title of this theme:
title="theme_voucher"

# functions:

generate_splash_sequence() {
	login_with_voucher
}

header() {
# Define a common header html for every page served
	gatewayurl=$(printf "${gatewayurl//%/\\x}")
	echo "<!DOCTYPE html>
		<html>
		<head>
		<meta http-equiv=\"Cache-Control\" content=\"no-cache, no-store, must-revalidate\">
		<meta http-equiv=\"Pragma\" content=\"no-cache\">
		<meta http-equiv=\"Expires\" content=\"0\">
		<meta charset=\"utf-8\">
		<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
		<link rel=\"shortcut icon\" href=\"/images/splash.jpg\" type=\"image/x-icon\">
		<link rel=\"stylesheet\" type=\"text/css\" href=\"/splash.css\">
		<title>$gatewayname</title>
		<style>
			body {
				margin: 0;
				padding: 0;
				min-height: 100vh;
				font-family: 'Georgia', 'Times New Roman', serif;
				background: linear-gradient(135deg, #1b0e07 0%, #2c1810 30%, #3e2518 60%, #1b0e07 100%);
				color: #e8ddd3;
			}

			.offset {
				background: rgba(44, 24, 16, 0.85);
				border-radius: 16px;
				margin: 20px auto;
				max-width: 440px;
				min-width: 200px;
				padding: 0;
				border: 1px solid rgba(193, 154, 107, 0.3);
				box-shadow: 0 8px 32px rgba(0, 0, 0, 0.5);
				overflow: hidden;
			}

			.insert {
				background: transparent;
				border: none;
				border-radius: 0;
				min-width: 200px;
				max-width: 100%;
				padding: 24px 28px;
			}

			.cafe-header {
				text-align: center;
				padding: 28px 20px 16px;
				border-bottom: 1px solid rgba(193, 154, 107, 0.2);
			}

			.cafe-icon {
				font-size: 2.8em;
				margin-bottom: 8px;
				display: block;
			}

			.cafe-name {
				font-size: 1.6em;
				font-weight: bold;
				color: #c19a6b;
				letter-spacing: 0.05em;
				margin: 0;
			}

			.cafe-tagline {
				font-size: 0.85em;
				color: #8a7565;
				margin-top: 4px;
				font-style: italic;
			}

			hr {
				border: none;
				height: 1px;
				background: linear-gradient(to right, transparent, rgba(193, 154, 107, 0.4), transparent);
				margin: 16px 0;
			}

			med-blue {
				font-size: 1.2em;
				color: #c19a6b;
				font-weight: bold;
				font-style: normal;
				display: block;
				text-align: center;
				margin-bottom: 8px;
			}

			big-red {
				font-size: 1.3em;
				color: #d4a574;
				font-weight: bold;
				display: block;
				text-align: center;
			}

			italic-black {
				font-size: 1em;
				color: #c4b5a5;
				font-weight: normal;
				font-style: italic;
			}

			.wifi-info {
				font-size: 0.75em;
				color: #6b5d52;
				text-align: center;
				margin: 8px 0;
			}

			form {
				text-align: center;
			}

			.form-group {
				margin: 14px 0;
				text-align: left;
			}

			.form-group label {
				display: block;
				font-size: 0.85em;
				color: #a89585;
				margin-bottom: 6px;
			}

			input[type=text], input[type=email], input[type=password], input[type=number], input[type=tel] {
				width: 100%;
				font-size: 1.1em;
				line-height: 2.2em;
				height: 2.4em;
				color: #e8ddd3;
				background: rgba(27, 14, 7, 0.6);
				border: 1px solid rgba(193, 154, 107, 0.4);
				border-radius: 8px;
				padding: 0 12px;
				font-family: 'Courier New', monospace;
				letter-spacing: 0.15em;
				text-align: center;
				box-sizing: border-box;
			}

			input[type=text]:focus {
				outline: none;
				border-color: #c19a6b;
				box-shadow: 0 0 0 2px rgba(193, 154, 107, 0.2);
			}

			input[type=checkbox] {
				accent-color: #c19a6b;
				margin-right: 6px;
				transform: scale(1.1);
			}

			.tos-label {
				font-size: 0.85em;
				color: #a89585;
				cursor: pointer;
			}

			input[type=submit], input[type=button] {
				font-size: 1em;
				line-height: 2.4em;
				height: 2.6em;
				font-weight: bold;
				border: none;
				border-radius: 10px;
				background: linear-gradient(135deg, #8b6914, #c19a6b);
				padding: 0 28px;
				color: #1b0e07;
				cursor: pointer;
				letter-spacing: 0.05em;
				margin-top: 8px;
				transition: opacity 0.2s;
				box-shadow: 0 2px 8px rgba(0, 0, 0, 0.3);
			}

			input[type=submit]:hover, input[type=button]:hover {
				opacity: 0.9;
			}

			.footer-section {
				text-align: center;
				padding: 16px 20px;
				border-top: 1px solid rgba(193, 154, 107, 0.15);
				font-size: 0.7em;
				color: #5a4d42;
			}

			.footer-section img {
				display: none;
			}

			.terms-content {
				font-size: 0.85em;
				color: #a89585;
				line-height: 1.6;
			}

			.terms-content b {
				color: #c19a6b;
			}

			.terms-content ol {
				padding-left: 20px;
			}

			.terms-content li {
				margin-bottom: 6px;
			}

			.success-msg {
				text-align: center;
				padding: 12px 0;
			}
		</style>
		</head>
		<body>
		<div class=\"offset\">
		<div class=\"cafe-header\">
			<span class=\"cafe-icon\">&#9749;</span>
			<div class=\"cafe-name\">$gatewayname</div>
			<div class=\"cafe-tagline\">Complimentary WiFi</div>
		</div>
		<div class=\"insert\" style=\"max-width:100%;\">
	"
}

footer() {
	# Define a common footer html for every page served
	year=$(date +'%Y')
	echo "
		</div>
		<div class=\"footer-section\">
			&copy; $year &middot; Powered by openNDS $version
		</div>
		</div>
		</body>
		</html>
	"

	exit 0
}

login_with_voucher() {
	# This is the simple click to continue splash page with no client validation.
	# The client is however required to accept the terms of service.

	if [ "$tos" = "accepted" ]; then
		#echo "$tos <br>"
		#echo "$voucher <br>"
		voucher_validation
		footer
	fi

	voucher_form
	footer
}

check_voucher() {

	# Maximum number of device logins per voucher
	MAX_USES=4

	# Track error type for user-facing messages
	voucher_error=""

	# Strict Voucher Validation for shell escape prevention - Only alphanumeric allowed.
	if validation=$(echo -n $voucher | grep -E "^[a-zA-Z0-9]{8}$"); then
		#echo "Voucher Validation successful, proceeding"
		: #no-op
	else
		voucher_error="invalid"
		return 1
	fi

	##############################################################################################################################
	# WARNING
	# The voucher roll is written to on every login
	# If its location is on router flash, this **WILL** result in non-repairable failure of the flash memory
	# and therefore the router itself. This will happen, most likely within several months depending on the number of logins.
	#
	# The location is set here to be the same location as the openNDS log (logdir)
	# By default this will be on the tmpfs (ramdisk) of the operating system.
	# Files stored here will not survive a reboot.

	voucher_roll="$logdir""vouchers.txt"

	#
	# In a production system, the mountpoint for logdir should be changed to the mount point of some external storage
	# eg a usb stick, an external drive, a network shared drive etc.
	#
	# See "Customise the Logfile location" at the end of this file
	#
	##############################################################################################################################

	# CSV format (8 fields): code,rate_down,rate_up,quota_down,quota_up,validity,first_punch,use_count
	sed_pattern="([a-zA-Z0-9-]+),([0-9]+),([0-9]+),([0-9]+),([0-9]+),([0-9]+),([0-9]+),([0-9]+)"

	output=$(grep $voucher $voucher_roll | head -n 1) # Store first occurence of voucher as variable
 	if [ $(echo -n $output | wc -w) -ge 1 ]; then
		current_time=$(date +%s)
		voucher_token=$(echo -n $output | sed -r "s#$sed_pattern#\1#")
		voucher_rate_down=$(echo -n $output | sed -r "s#$sed_pattern#\2#")
		voucher_rate_up=$(echo -n $output | sed -r "s#$sed_pattern#\3#")
		voucher_quota_down=$(echo -n $output | sed -r "s#$sed_pattern#\4#")
		voucher_quota_up=$(echo -n $output | sed -r "s#$sed_pattern#\5#")
		voucher_time_limit=$(echo -n $output | sed -r "s#$sed_pattern#\6#")
		voucher_first_punched=$(echo -n $output | sed -r "s#$sed_pattern#\7#")
		voucher_use_count=$(echo -n $output | sed -r "s#$sed_pattern#\8#")

		# Set limits according to voucher
		upload_rate=$voucher_rate_up
		download_rate=$voucher_rate_down
		upload_quota=$voucher_quota_up
		download_quota=$voucher_quota_down

		if [ $voucher_first_punched -eq 0 ]; then
			# First use - punch the voucher with timestamp and set use_count to 1
			voucher_expiration=$(($current_time + $voucher_time_limit * 60))
			sessiontimeout=$voucher_time_limit
			# Delete old line and write updated line
			sed -i "/$voucher/d" $voucher_roll
			echo "$voucher_token,$voucher_rate_down,$voucher_rate_up,$voucher_quota_down,$voucher_quota_up,$voucher_time_limit,$current_time,1" >> $voucher_roll
			return 0
		else
			# Voucher has been used before - check expiration
			voucher_expiration=$(($voucher_first_punched + $voucher_time_limit * 60))

			if [ $current_time -le $voucher_expiration ]; then
				# Still within validity window - check use count
				if [ $voucher_use_count -ge $MAX_USES ]; then
					voucher_error="max_uses"
					return 1
				fi
				time_remaining=$(( ($voucher_expiration - $current_time) / 60 ))
				sessiontimeout=$time_remaining
				# Increment use count
				new_count=$(($voucher_use_count + 1))
				sed -i "/$voucher/d" $voucher_roll
				echo "$voucher_token,$voucher_rate_down,$voucher_rate_up,$voucher_quota_down,$voucher_quota_up,$voucher_time_limit,$voucher_first_punched,$new_count" >> $voucher_roll
				return 0
			else
				# Voucher has expired - delete from roll
				sed -i "/$voucher/"d $voucher_roll
				voucher_error="expired"
				return 1
			fi
		fi
	else
		voucher_error="not_found"
		return 1
	fi

	# Should not get here
	return 1
}

voucher_validation() {
	originurl=$(printf "${originurl//%/\\x}")

	check_voucher
	if [ $? -eq 0 ]; then

		# Refresh quotas with ones imported from the voucher roll.
		quotas="$sessiontimeout $upload_rate $download_rate $upload_quota $download_quota"
		# Set voucher used (useful if for accounting reasons you track who received which voucher)
		userinfo="$title - $voucher"

		# Authenticate and write to the log - returns with $ndsstatus set
		auth_log

		# output the landing page - note many CPD implementations will close as soon as Internet access is detected
		# The client may not see this page, or only see it briefly
		auth_success="
			<div class=\"success-msg\">
				<big-red>
					&#9989; You're Connected!
				</big-red>
				<hr>
				<p>
					<italic-black>
						Enjoy your browsing. Your session is valid for $sessiontimeout minutes.
					</italic-black>
				</p>
				<p style=\"font-size:0.85em; color:#8a7565;\">
					Your device originally requested<br><b>$originurl</b>
				</p>
				<form>
					<input type=\"button\" VALUE=\"Continue\" onClick=\"location.href='$originurl'\" >
				</form>
			</div>
			<hr>
		"
		auth_fail="
			<div class=\"success-msg\">
				<big-red>
					Connection Failed
				</big-red>
				<hr>
				<p>
					<italic-black>
						Your login attempt may have timed out. Please try again.
					</italic-black>
				</p>
				<form>
					<input type=\"button\" VALUE=\"Try Again\" onClick=\"location.href='$originurl'\" >
				</form>
			</div>
			<hr>
		"

		if [ "$ndsstatus" = "authenticated" ]; then
			echo "$auth_success"
		else
			echo "$auth_fail"
		fi
	else
		# Show specific error message based on failure type
		if [ "$voucher_error" = "max_uses" ]; then
			error_title="Device Limit Reached"
			error_detail="This voucher has already been used on the maximum number of devices (4)."
		elif [ "$voucher_error" = "expired" ]; then
			error_title="Voucher Expired"
			error_detail="This voucher has expired. Please use a new voucher."
		elif [ "$voucher_error" = "not_found" ]; then
			error_title="Voucher Not Found"
			error_detail="The code you entered was not recognized. Please check your receipt and try again."
		else
			error_title="Invalid Voucher"
			error_detail="Please enter a valid 8-character voucher code."
		fi

		echo "
			<div class=\"success-msg\">
				<big-red>$error_title</big-red>
				<p style=\"color:#a89585;\">$error_detail</p>
				<form>
					<input type=\"button\" VALUE=\"Try Again\" onClick=\"location.href='$originurl'\" >
				</form>
			</div>
		"
	fi

	# Serve the rest of the page:
	read_terms
	footer
}

voucher_form() {
	# Define a click to Continue form

	# From openNDS v10.2.0 onwards, QL code scanning is supported to pre-fill the "voucher" field in this voucher_form page.
	#
	# The QL code must be of the link type and be of the following form:
	#
	# http://[gatewayfqdn]/login?voucher=[voucher_code]
	#
	# where [gatewayfqdn] defaults to status.client (can be set in the config)
	# and [voucher_code] is of course the unique voucher code for the current user

	# Get the voucher code:

	voucher_code=$(echo "$cpi_query" | awk -F "voucher%3d" '{printf "%s", $2}' | awk -F "%26" '{printf "%s", $1}')

	echo "
		<med-blue>
			Enter Your Voucher Code
		</med-blue>
		<p style=\"text-align:center; font-size:0.85em; color:#8a7565; margin-top:4px;\">
			Your code is printed on your purchase receipt
		</p>
		<hr>
		<form action=\"/opennds_preauth/\" method=\"get\">
			<input type=\"hidden\" name=\"fas\" value=\"$fas\">
			<div class=\"form-group\">
				<label>Voucher Code</label>
				<input type=\"text\" name=\"voucher\" value=\"$voucher_code\" placeholder=\"e.g. A3KF9BX2\" maxlength=\"8\" autocomplete=\"off\" autocapitalize=\"characters\" required>
			</div>
			<div class=\"form-group\" style=\"text-align:center;\">
				<label class=\"tos-label\">
					<input type=\"checkbox\" name=\"tos\" value=\"accepted\" required>
					I accept the <a href=\"#\" style=\"color:#c19a6b;\" onclick=\"document.getElementById('terms-section').style.display='block'; return false;\">Terms of Service</a>
				</label>
			</div>
			<input type=\"submit\" value=\"Connect to WiFi\">
		</form>
		<div class=\"wifi-info\">
			<br>Device: $clientmac
		</div>
	"

	echo "<div id=\"terms-section\" style=\"display:none;\">"
	read_terms
	echo "</div>"
	footer
}

read_terms() {
	#terms of service button
	echo "
		<hr>
		<form action=\"/opennds_preauth/\" method=\"get\">
			<input type=\"hidden\" name=\"fas\" value=\"$fas\">
			<input type=\"hidden\" name=\"terms\" value=\"yes\">
			<input type=\"submit\" value=\"Read Terms of Service\">
		</form>
	"
}

display_terms() {
	# This is the all important "Terms of service"
	# Edit this long winded generic version to suit your requirements.
	####
	# WARNING #
	# It is your responsibility to ensure these "Terms of Service" are compliant with the REGULATIONS and LAWS of your Country or State.
	# In most locations, a Privacy Statement is an essential part of the Terms of Service.
	####

	echo "<div class=\"terms-content\">"

	#Privacy
	echo "
		<b>Privacy</b>
		<p>
			By logging in to the system, you grant your permission for this system to store any data you provide for
			the purposes of logging in, along with the networking parameters of your device that the system requires to function.
			All information is stored for your convenience and for the protection of both yourself and us.
			All information collected by this system is stored in a secure manner and is not accessible by third parties.
		</p><hr>
	"

	# Terms of Service
	echo "
		<b>Terms of Service for this Hotspot</b>
		<p>Access is granted on a basis of trust that you will NOT misuse or abuse that access in any way.</p>
		<form>
			<input type=\"button\" VALUE=\"Back\" onClick=\"history.go(-1);return true;\">
		</form>
		<hr>
	"

	# Proper Use
	echo "
		<b>Proper Use</b>
		<p>
			This Hotspot provides a wireless network that allows you to connect to the Internet.
			<b>Use of this Internet connection is provided in return for your FULL acceptance of these Terms Of Service.</b>
		</p>
		<p>
			<b>You agree</b> that you are responsible for providing security measures that are suited for your intended use of the Service.
			For example, you shall take full responsibility for taking adequate measures to safeguard your data from loss.
		</p>
		<p>
			While the Hotspot uses commercially reasonable efforts to provide a secure service,
			the effectiveness of those efforts cannot be guaranteed.
		</p>
		<p>
			<b>You may</b> use the technology provided to you by this Hotspot for the sole purpose
			of using the Service as described here.
			You must immediately notify the Owner of any unauthorized use of the Service or any other security breach.<br><br>
			We will give you an IP address each time you access the Hotspot, and it may change.
			<br>
			<b>You shall not</b> program any other IP or MAC address into your device that accesses the Hotspot.
			You may not use the Service for any other reason, including reselling any aspect of the Service.
			Other examples of improper activities include, without limitation:
		</p>
			<ol>
				<li>
					downloading or uploading such large volumes of data that the performance of the Service becomes
					noticeably degraded for other users for a significant period;
				</li>
				<li>
					attempting to break security, access, tamper with or use any unauthorized areas of the Service;
				</li>
				<li>
					removing any copyright, trademark or other proprietary rights notices contained in or on the Service;
				</li>
				<li>
					attempting to collect or maintain any information about other users of the Service
					(including usernames and/or email addresses) or other third parties for unauthorized purposes;
				</li>
				<li>
					logging onto the Service under false or fraudulent pretenses;
				</li>
				<li>
					creating or transmitting unwanted electronic communications such as SPAM or chain letters to other users
					or otherwise interfering with other user's enjoyment of the service;
				</li>
				<li>
					transmitting any viruses, worms, defects, Trojan Horses or other items of a destructive nature; or
				</li>
				<li>
					using the Service for any unlawful, harassing, abusive, criminal or fraudulent purpose.
				</li>
			</ol>
	"

	# Content Disclaimer
	echo "
		<hr>
		<b>Content Disclaimer</b>
		<p>
			The Hotspot Owners do not control and are not responsible for data, content, services, or products
			that are accessed or downloaded through the Service.
			The Owners may, but are not obliged to, block data transmissions to protect the Owner and the Public.
		</p>
		The Owners, their suppliers and their licensors expressly disclaim to the fullest extent permitted by law,
		all express, implied, and statutary warranties, including, without limitation, the warranties of merchantability
		or fitness for a particular purpose.
		<br><br>
		The Owners, their suppliers and their licensors expressly disclaim to the fullest extent permitted by law
		any liability for infringement of proprietory rights and/or infringement of Copyright by any user of the system.
		Login details and device identities may be stored and be used as evidence in a Court of Law against such users.
		<br>
	"

	# Limitation of Liability
	echo "
		<hr><b>Limitation of Liability</b>
		<p>
			Under no circumstances shall the Owners, their suppliers or their licensors be liable to any user or
			any third party on account of that party's use or misuse of or reliance on the Service.
		</p>
		<hr><b>Changes to Terms of Service and Termination</b>
		<p>
			We may modify or terminate the Service and these Terms of Service and any accompanying policies,
			for any reason, and without notice, including the right to terminate with or without notice,
			without liability to you, any user or any third party. Please review these Terms of Service
			from time to time so that you will be apprised of any changes.
		</p>
		<p>
			We reserve the right to terminate your use of the Service, for any reason, and without notice.
			Upon any such termination, any and all rights granted to you by this Hotspot Owner shall terminate.
		</p>
	"

	# Indemnity
	echo "
		<hr><b>Indemnity</b>
		<p>
			<b>You agree</b> to hold harmless and indemnify the Owners of this Hotspot,
			their suppliers and licensors from and against any third party claim arising from
			or in any way related to your use of the Service, including any liability or expense arising from all claims,
			losses, damages (actual and consequential), suits, judgments, litigation costs and legal fees, of every kind and nature.
		</p>
		<hr>
		<form>
			<input type=\"button\" VALUE=\"Back\" onClick=\"history.go(-1);return true;\">
		</form>
	"

	echo "</div>"
	footer
}

#### end of functions ####


#################################################
#						#
#  Start - Main entry point for this Theme	#
#						#
#  Parameters set here overide those		#
#  set in libopennds.sh			#
#						#
#################################################

# Quotas and Data Rates
#########################################
# Set length of session in minutes (eg 24 hours is 1440 minutes - if set to 0 then defaults to global sessiontimeout value):
# eg for 100 mins:
# sessiontimeout="100"
#
# eg for 20 hours:
# sessiontimeout=$((20*60))
#
# eg for 20 hours and 30 minutes:
# sessiontimeout=$((20*60+30))
sessiontimeout="0"

# Set Rate and Quota values for the client
# The session length, rate and quota values could be determined by this script, on a per client basis.
# rates are in kb/s, quotas are in kB. - if set to 0 then defaults to global value).
upload_rate="0"
download_rate="0"
upload_quota="0"
download_quota="0"

quotas="$sessiontimeout $upload_rate $download_rate $upload_quota $download_quota"

# Define the list of Parameters we expect to be sent sent from openNDS ($ndsparamlist):
# Note you can add custom parameters to the config file and to read them you must also add them here.
# Custom parameters are "Portal" information and are the same for all clients eg "admin_email" and "location"
ndscustomparams=""
ndscustomimages=""
ndscustomfiles=""

ndsparamlist="$ndsparamlist $ndscustomparams $ndscustomimages $ndscustomfiles"

# The list of FAS Variables used in the Login Dialogue generated by this script is $fasvarlist and defined in libopennds.sh
#
# Additional custom FAS variables defined in this theme should be added to $fasvarlist here.
additionalthemevars="tos voucher"

fasvarlist="$fasvarlist $additionalthemevars"

# You can choose to define a custom string. This will be b64 encoded and sent to openNDS.
# There it will be made available to be displayed in the output of ndsctl json as well as being sent
#	to the BinAuth post authentication processing script if enabled.
# Set the variable $binauth_custom to the desired value.
# Values set here can be overridden by the themespec file

#binauth_custom="This is sample text sent from \"$title\" to \"BinAuth\" for post authentication processing."

# Encode and activate the custom string
#encode_custom

# Set the user info string for logs (this can contain any useful information)
userinfo="$title"

##############################################################################################################################
# Customise the Logfile location.
##############################################################################################################################
#Note: the default uses the tmpfs "temporary" directory to prevent flash wear.
# Override the defaults to a custom location eg a mounted USB stick.
#mountpoint="/mylogdrivemountpoint"
#logdir="$mountpoint/ndslog/"
#logname="ndslog.log"
