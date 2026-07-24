## Installation and Usage
- Download the Bash Script
- Make it executable using
`chmod +x certipy_enrollment_filter.sh`
- To print out the help menu
`./certipy_enrollment_filter.sh -h`

```bash
─$  ./certipy_enrollment_filter.sh -h                            
Certipy Enrollment Filter
Version: 1.0
Author : Natius


Usage:

  certipy_enrollment_filter.sh [OPTIONS]

Options:

  -f <file>     Specify the Certipy JSON file.
  -h            Display this help menu.
  -v            Display version.

Description:

  Enumerates certificate templates containing
  abnormal enrollment rights from a Certipy JSON export.

Examples:

  certipy_enrollment_filter.sh
  certipy_enrollment_filter.sh -f certipy.json
  certipy_enrollment_filter.sh -h

```
- To enumerate a Certipy generated JSON
`./certipy_enrollment_filter.sh -f <path_to_certipy_json_file>`

```bash
$ ./certipy_enrollment_filter.sh -f 20260724175822_Certipy.json
Certipy Enrollment Filter
Version: 1.0
Author : Natius

[*] Checking dependencies...
[+] jq found.
[+] Loaded: 20260724175822_Certipy.json
[*] Enumerating abnormal enrollment rights...

============================================================
Template Name: UpdateSrv

Enrollment Rights:
  • LOGGING.HTB\IT
  • LOGGING.HTB\Domain Admins
  • LOGGING.HTB\Enterprise Admins

Abnormal Enrollment Rights:
  • LOGGING.HTB\IT


============================================================
Template Name: EFS

Enrollment Rights:
  • LOGGING.HTB\Domain Admins
  • LOGGING.HTB\Domain Users
  • LOGGING.HTB\Enterprise Admins

Abnormal Enrollment Rights:
  • LOGGING.HTB\Domain Users


============================================================
Template Name: ClientAuth

Enrollment Rights:
  • LOGGING.HTB\Domain Admins
  • LOGGING.HTB\Domain Users
  • LOGGING.HTB\Enterprise Admins

Abnormal Enrollment Rights:
  • LOGGING.HTB\Domain Users


============================================================
Template Name: UserSignature

Enrollment Rights:
  • LOGGING.HTB\Domain Admins
  • LOGGING.HTB\Domain Users
  • LOGGING.HTB\Enterprise Admins

Abnormal Enrollment Rights:
  • LOGGING.HTB\Domain Users


============================================================
Template Name: User

Enrollment Rights:
  • LOGGING.HTB\Domain Admins
  • LOGGING.HTB\Domain Users
  • LOGGING.HTB\Enterprise Admins

Abnormal Enrollment Rights:
  • LOGGING.HTB\Domain Users



============================================================
Enumeration Summary
============================================================
Interesting Templates : 5
[+] Enumeration completed successfully.
```
