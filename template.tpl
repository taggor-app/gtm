___INFO___

{
  "type": "TAG",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Taggor",
  "categories": [
    "UTILITY"
  ],
  "brand": {
    "id": "brand_dummy",
    "displayName": ""
  },
  "description": "Loads the Taggor script of one site, so the components published to that site appear on the pages where the tag fires. It takes the site key and nothing else.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "TEXT",
    "name": "siteKey",
    "displayName": "Site key",
    "simpleValueType": true,
    "alwaysInSummary": true,
    "valueHint": "st_abcdefghij",
    "help": "The key of one environment of your Taggor site: the production key on the live website, the staging key on a test copy. The Taggor portal shows both on the page of the site.",
    "valueValidators": [
      {
        "type": "NON_EMPTY",
        "errorMessage": "Enter the site key."
      },
      {
        "type": "REGEX",
        "args": [
          "^st_[a-z2-7]{10}$"
        ],
        "errorMessage": "A site key is st_ followed by 10 characters, each a lowercase letter or a digit from 2 to 7."
      }
    ]
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

// Loads the Taggor script of one site: https://cdn.taggorcdn.com/s/<site key>.js
const injectScript = require('injectScript');
const logToConsole = require('logToConsole');
const makeString = require('makeString');
const queryPermission = require('queryPermission');

const LOADER_PREFIX = 'https://cdn.taggorcdn.com/s/';
const KEY_PREFIX = 'st_';
const KEY_ALPHABET = 'abcdefghijklmnopqrstuvwxyz234567';
const KEY_LENGTH = 13;

// A site key is "st_" and ten characters, each a lowercase letter or a digit from 2 to 7. The
// field checks the same, but a field filled with a variable is only known on the page, so the
// value is checked again here before it becomes part of an address.
const isSiteKey = (key) => {
  if (key.length !== KEY_LENGTH || key.indexOf(KEY_PREFIX) !== 0) {
    return false;
  }
  for (let i = KEY_PREFIX.length; i < KEY_LENGTH; i++) {
    if (KEY_ALPHABET.indexOf(key.charAt(i)) === -1) {
      return false;
    }
  }
  return true;
};

const refuse = (reason) => {
  logToConsole('Taggor: ' + reason + ' Nothing was loaded.');
  data.gtmOnFailure();
};

const siteKey = makeString(data.siteKey);
if (!isSiteKey(siteKey)) {
  return refuse('the site key is not valid.');
}

const url = LOADER_PREFIX + siteKey + '.js';
if (!queryPermission('inject_script', url)) {
  return refuse('this page does not allow the Taggor script.');
}

// The address is also the cache token: a tag that fires twice adds the script once.
injectScript(url, data.gtmOnSuccess, data.gtmOnFailure, url);


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "inject_script",
        "versionId": "1"
      },
      "param": [
        {
          "key": "urls",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "https://cdn.taggorcdn.com/s/*"
              }
            ]
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "logging",
        "versionId": "1"
      },
      "param": [
        {
          "key": "environments",
          "value": {
            "type": 1,
            "string": "debug"
          }
        }
      ]
    },
    "clientAnnotations": {
      "isEditedByUser": true
    },
    "isRequired": true
  }
]


___TESTS___

scenarios:
- name: A valid site key loads the script of that site from the Taggor CDN
  code: |-
    runCode({siteKey: 'st_abcdefghij'});

    assertThat(injected).isEqualTo([{
      url: 'https://cdn.taggorcdn.com/s/st_abcdefghij.js',
      cacheToken: 'https://cdn.taggorcdn.com/s/st_abcdefghij.js'
    }]);
    assertApi('gtmOnSuccess').wasCalled();
    assertApi('gtmOnFailure').wasNotCalled();
- name: A site key made of the digits 2 to 7 is valid
  code: |-
    runCode({siteKey: 'st_2345672345'});

    assertThat(injected.length).isEqualTo(1);
    assertThat(injected[0].url).isEqualTo('https://cdn.taggorcdn.com/s/st_2345672345.js');
    assertApi('gtmOnSuccess').wasCalled();
- name: A script that fails to load reports the failure
  code: |-
    scriptLoads = false;

    runCode({siteKey: 'st_abcdefghij'});

    assertThat(injected.length).isEqualTo(1);
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
- name: An empty site key loads nothing
  code: |-
    runCode({siteKey: ''});
    runCode({});

    assertRefused();
- name: A site key with the wrong length loads nothing
  code: |-
    // The long sample is written in pieces: whole, a secret scanner takes it for a key.
    runCode({siteKey: 'st_abcdefghi'});
    runCode({siteKey: 'st_abcdefghijk'});
    runCode({siteKey: 'st_' + '0123456789' + 'abcdefghjkmnpqrs'});

    assertRefused();
- name: A site key with a character outside a to z and 2 to 7 loads nothing
  code: |-
    // The samples that end in digits are written in pieces, for the same reason.
    runCode({siteKey: 'st_ABCDEFGHIJ'});
    runCode({siteKey: 'st_abcdefgh' + '01'});
    runCode({siteKey: 'st_abcdefgh' + '89'});
    runCode({siteKey: 'st_abcdefgh-_'});
    runCode({siteKey: 'st_abcdefgh.j'});
    runCode({siteKey: 'st_abcde ghij'});

    assertRefused();
- name: A site key without the st_ prefix loads nothing
  code: |-
    runCode({siteKey: 'abcdefghijklm'});
    runCode({siteKey: 'ST_abcdefghij'});
    runCode({siteKey: 'xst_abcdefghi'});

    assertRefused();
- name: A value that tries to change the address loads nothing
  code: |-
    runCode({siteKey: 'st_abcdef/../'});
    runCode({siteKey: 'st_abcde?x=1#'});
    runCode({siteKey: '//evil.test/x'});
    runCode({siteKey: 'st_abcdefghij.js'});

    assertRefused();
- name: A value that is not text loads nothing
  code: |-
    runCode({siteKey: 1234567890123});
    runCode({siteKey: ['st_abcdefghij', 'st_abcdefghij']});
    runCode({siteKey: {key: 'st_abcdefghij'}});
    runCode({siteKey: true});

    assertRefused();
- name: A page that refuses the Taggor address loads nothing
  code: |-
    mock('queryPermission', false);

    runCode({siteKey: 'st_abcdefghij'});

    assertApi('queryPermission').wasCalledWith('inject_script', 'https://cdn.taggorcdn.com/s/st_abcdefghij.js');
    assertRefused();
setup: |-
  const injected = [];
  let scriptLoads = true;

  mock('injectScript', (url, onSuccess, onFailure, cacheToken) => {
    injected.push({url: url, cacheToken: cacheToken});
    if (scriptLoads) {
      onSuccess();
    } else {
      onFailure();
    }
  });

  const assertRefused = () => {
    assertThat(injected).isEmpty();
    assertApi('injectScript').wasNotCalled();
    assertApi('gtmOnFailure').wasCalled();
    assertApi('gtmOnSuccess').wasNotCalled();
  };


___NOTES___

The Taggor tag template for Google Tag Manager. Source and tests: see README.md.
