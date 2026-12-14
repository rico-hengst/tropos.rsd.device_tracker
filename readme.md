

<!-- Improved compatibility of back to top link: See: https://github.com/othneildrew/Best-README-Template/pull/73 -->
<a id="readme-top"></a>
<!--
*** Thanks for checking out the Best-README-Template. If you have a suggestion
*** that would make this better, please fork the repo and create a pull request
*** or simply open an issue with the tag "enhancement".
*** Don't forget to give the project a star!
*** Thanks again! Now go create something AMAZING! :D
-->



<!-- PROJECT SHIELDS -->
<!--
*** I'm using markdown "reference style" links for readability.
*** Reference links are enclosed in brackets [ ] instead of parentheses ( ).
*** See the bottom of this document for the declaration of the reference variables
*** for contributors-url, forks-url, etc. This is an optional, concise syntax you may use.
*** https://www.markdownguide.org/basic-syntax/#reference-style-links
-->
[![Contributors][contributors-shield]][contributors-url] [![License][license.shield]][license-url]




<!-- PROJECT LOGO -->
<br />
<div align="centerv" style="margin-bottom: 7ex;">
    <img src="static/images/logbook_logo2_pink.png" alt="Logo" height="100">
</div>


<!-- ABOUT THE PROJECT -->
## About The Project
[![Python][python.org]][python-url] [![Flask][flask.python]][flask-url] [![Bootstrap][Bootstrap.com]][Bootstrap-url] [![s][D3.js]][D3-url]


Device tracker is the name of a Python Flask App that provide some services to track the location history of mobile research devices.

Assumption:

* devices are "mobile" and change their position (earth surface) from time to time




<p align="right">(<a href="#readme-top">back to top</a>)</p>



<!-- GETTING STARTED -->
## Getting Started

### Installation


1. Clone the repo

   ```bash
   git clone https://github.com/rico-hengst/tropos.rsd.device_tracker.git <your_project_directory>

   # enter directory
   cd <your_project_directory>
   ```
2. Install Python env and packages
    * via conda

   ```bash
   # create python env and install packages
   conda create --name myenv --file environment.yml

   # activate env
   conda activate myenv
   ```

   * via venv

   ```bash
   # Create a new venv
   python -m venv myenv

   # Activate it
   source myenv/bin/activate

   # Install from requirements
   pip install -r requirements.txt
   ```

### Config

* Default config file: ```config/dv.config```
  * you can use the file as it is or create another one somewhere else
  * make sure that the content and structure is based on the default config
  * the config file contains preference about the logging and the name path name of the device tracker data file, etc.
  ```json
  {
      "user_credentials_file"   : "../config/users.json",
      "device_tracker_file"     : "../config/device_tracker_imported.json",
      "logfile"                 : "../log/lucky.log",
      "loglevel_STDOUT"         : "DEBUG",
      "loglevel_LOGFILE"        : "DEBUG"
  }
  ```
* When starting the application, the ENV variable "APP_CONFIG_PATH" should be exported
    * that ENV variable contains the name of the config file that will be used

* The user management is based on the ```user_credential_file```, in principle two user groups exists: admin, default user(s).
  * The add/edit options of device tracker records will be administed by the ```class_edit_roles``` as individual user access right. The user is able to add/edit devices, history, and calibration records if his  ```class_edit_roles``` contains the related ```class```[0] attribute (see metadata sub-record at the full json example somes lines below).
  ```json
  {
    "users": {
      "admin": {
        "password_hash": "sha256:...",
        "salt": "...",
        "class_edit_roles": [
          "lidar",
          "radar",
          ...
        ],
        "access": "readwrite"
      },
      "rsd-car": {
        ...
      },
      ...
  ```
  * Please make sure that a user "admin" exists. Some add features are tailored to this user.

**NOTE**: in case of live application do modify the name of the ```config file``` and the name of the ```user_credentials_file``` and make sure that files are not part of that repository


### Usage: Start the application

* local test server

```bash
# enter directory
cd <your_project_directory>/src

# execute flask application

export APP_CONFIG_PATH=../config/dv.config; flask --app dv_app.py --debug run --host 0.0.0.0 --port 5555


```
* as system service via system service file

```bash
cd <your_project_directory>/src/system.d_service

# follow the instructions to install service unit file: test server or unicorn balancer
# get help
./create_systemd_service.sh -h

# create service file
./create_systemd_service.sh ...

# follow the instructions to install the service
```



### Usage: Import
Import device tracker records from old TROPOS device tracker.

Keep in mind, the script will overwrite **already existing device records** in the device_tracker_improved appplication by the device records with the identic key names taken from the old device tracker [rsd2 device tracker](https://rsd2.tropos.de/device-tracking/api).

```bash
cd <your_project_directory>/src
export APP_CONFIG_PATH=../config/dv.config; python importer.py
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

### Usage: user administration

* register new user accounts
    * via web: user "admin", see navbar +1 button
    * via cmd: ```export APP_CONFIG_PATH=../config/dv.config; python -c "import fhelper; fhelper.add_user('testuser','my_password')"```


### Usage: API

Via the API you will get a reduced list of devices and their filtered history records.
Each returned device includes all related metadata and all related calibration records.

The API output options are
* json format [http???/api-json](http://127.0.0.1:5555/api-json)
* visualisation [http???/api-vis](http://127.0.0.1:5555/api-vis)
* html rendered table [http???/api-tab](http://127.0.0.1:5555/api-tab)

The API keywords are (\*=case in-sensitive, match substring) :
* device\*
* locationname\*
* country
* campaign\*
* platform\*
* uuid (device->history)
* class0\* (check first element in class array)
* class\* (check all elements in array)
* pid\* (dervice pid)
* date
    * case single date: date=2026-11-17+18%3A24
    * case two dates: date=2026-11-17+18%3A24&date=2026-11-16+18%3A24





### Authors

* RH [![ORCID iD](https://img.shields.io/badge/-ORCID-A6CE39?logo=orcid&logoColor=white)](https://orcid.org/0000-0001-8994-5868)
* AK [![ORCID iD](https://img.shields.io/badge/-ORCID-A6CE39?logo=orcid&logoColor=white)](https://orcid.org/0009-0006-0981-5865)





### Copyright and license [![GNU V3][license.shield]][license-url]
This application is free software, licensed under GNU v3.0.

## Appendix

### Data structure

The device tracker data are stored in json format.
An API is provided to access the data, see later on.

* Each record of the data has a key with the unique keyname of the device.
```json
{
    "<device_keyname>":
    {
        "calibration": [],
        "history": [],
        "metadata": { }
    }
}
```

* The metadata sub-record contains several common info to the device. The structure of the metadata part is defined at [config/schema_device.json](config/schema_device.json).
```json
"metadata":
{
    "class":                [ARRAY of STRINGS],
    "created":              TIMESTAMP,
    "description":           STRING,
    "device_manufacturer" : {},
    "device_model":         {},
    "is_platforn":          BOOLEAN,
    "name":                 STRING,
    "owner":                {}
}
```
* the structure of the metadata sub-sub-records ```device_manufacturer, device_model, owner``` you will find at the data structure example below
* to provide and label multiple unique serial and inventory numbers, the keys ```metadata.device_model.serial, metadata.owner.inv``` should be used in that way
```json
# metadata.device_model.serial:
{
    "MyUniqueLabel":"1239943DH991",
    "SerialID":"PL213441",
       ...
}
```
```json
# metadata.owner.inv:
{
    "MyUniqueLabel":"888131",
    ...
}
```
* The history part contains a list of location information where the instrument took the measurements. The structure of the history record is defined at [config/schema_history.json](config/schema_history.json).
* The calibration part contains a list of already realized calibrations of the device. The structure of the calibration record is defined at [config/schema_calibration.json](config/schema_calibration.json).
* Example
```json
# full example of a single device record
{
    "ms-21_sn445566a": {
        "metadata": {
            "class": [
                "radiation",
                "pygeometer"
            ],
            "created": "2026-08-10T06:55:35Z",
            "description": "",
            "device_manufacturer": {
                "address": "EKO Instruments Europe B.V. Lulofsstraat 55, Unit 28 2521 AL, Den Haag Netherlands",
                "contact": "",
                "name": "EKO"
            },
            "device_model": {
                "description": "Research-grade, accurate, and robust, the MS-21 measures longwave downwelling radiation and longwave net radiation in a wide spectral band and delivers superior stability independent of the sensors\u2019 operating temperature.",
                "name": "MS-21",
                "pid": "",
                "purchased": "2022-01-01T12:00:00Z",
                "serial": {
                    "ManufactSN#2026100816384512#": "2345IIO88"
                }
            },
            "is_platform": false,
            "name": "MS-21_SN445566a",
            "owner": {
                "address": "",
                "contact": "x@tropos.de",
                "inv": {
                  "TINV#2026100816384517#": "2026001",
                  "TINV2#2026100816384519#": "20889H"
                },
                "name": "TROPOS"
            }
        },
        "calibration": [
            {
                "calibration_coefficient_uncertainties": [
                  0.007,
                  1.3,
                  0.005
                ],
                "calibration_coefficients": [
                  0.11992,
                  -22.3,
                  0.3
                ],
                "calibration_equation": "calibrated irradiance = voltage*calibration_factor",
                "certificate_id": "S25000039900-EX25",
                "certificate_issuance_date": "2023-07-03T12:12:12Z",
                "description": "",
                "performed_at": "DWD",
                "performed_by": "Ak Hein",
                "performed_period_dates": [
                  "2023-07-03T12:12:12Z",
                  "2023-07-13T12:12:12Z"
                ],
                "performed_repeats": 1,
                "record_created_date": "2024-08-03T12:12:12Z",
                "temperature_correction_coefficients": [
                  5.6111e-06,
                  -0.000129,
                  -6.0915e-05
                ],
                "temperature_correction_equation": "BTC: U/U0= a*T^2+b*T+c",
                "used_method": "ISO9846 continuos sun-and-shade method",
                "used_reference": "",
                "uuid": "d3r1234214tz4z3z23z5z3zr",
                "valid_period_dates": [
                  "2023-08-03T00:12:12Z",
                  "2024-08-03T12:12:12Z"
                ]
            },
            {
                ...
            }
        ],
        "history": [
            {
                "created": "2026-08-10T07:03:54Z",
                "location": {
                  "country": "Cabo Verde",
                  "is_mobile": false,
                  "lat": 16.878,
                  "lon": -24.995,
                  "name": "Mindelo"
                },
                "platform": [
                  "TARO"
                ],
                "startdate": "2023-09-24T12:12:12Z",
                "stopdate": "2023-12-01T00:12:12Z",
                "uuid": "a66bd642-9489-11f1-ac24-cc2f71a772c7"
            },
            {
                "created": "2026-08-10T07:03:54Z",
                "location": {
                  "country": "Germany",
                  "is_mobile": false,
                  "lat": 51.525507,
                  "lon": 12.927753,
                  "name": "Melpitz"
                },
                "platform": [
                  "TARO"
                ],
                "startdate": "2024-01-24T12:12:12Z",
                "stopdate": "2024-12-01T00:12:12Z",
                "uuid": "a66bd6ec-9489-11f1-ac24-cc2f71a772c7"
            },
            {
                ...
            }
        ]
    },
    "Device_2" : {
        ...
    }
}
```





<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->
[contributors-shield]: https://img.shields.io/github/contributors/rico-hengst/tropos.rsd.device_tracker?color=pink
[contributors-url]: https://github.com/rico-hengst/tropos.rsd.device_tracker/graphs/contributors?
[license.shield]: https://img.shields.io/badge/license-GNU/GPLv3-pink
[license-url]: https://www.gnu.org/licenses/gpl-3.0.de.html
[Bootstrap.com]: https://img.shields.io/badge/-Bootstrap_5-7952B3?style=flat&logo=bootstrap&logoColor=white
[Bootstrap-url]: https://getbootstrap.com
[JQuery.com]: https://img.shields.io/badge/jQuery-0769AD?logo=jQuery&logoColor=white
[JQuery-url]: https://jquery.com
[python.org]: https://img.shields.io/badge/python-%3E=3.11-blue?logo=python
[python-url]: https://www.python.org/
[flask.python]: https://img.shields.io/badge/Python-flask-blue
[flask-url]: https://github.com/pallets/flask
[D3.js]: https://img.shields.io/badge/D3.JS-%23000000.svg?style=flat&logo=D3&logoColor=#ff823e
[D3-url]: https://d3js.org/
