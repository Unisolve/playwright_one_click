# How to use this playwright test environment

## First time use - add your login details

You'll need to create a "local.config.json" file in the cmic_test directory

```bash
$ cd tests/cmic_test/

User@DESKTOP-K78MEFU MINGW64 ~/Unisolve/trum/playwright_one_click/tests/cmic_test
$ cp local.config.template.json local.config.json

User@DESKTOP-K78MEFU MINGW64 ~/Unisolve/trum/playwright_one_click/tests/cmic_test
$ vi local.config.json
```

The completed "local.config.json" file should look like this (but with your username and password):

```json
{
  "login": {
    "username": "xxxx",
    "password": "yyyy"
  }
}
```

## Run the login/logout test

```bash
cd tests/cmic_test/

DEBUG=true npx playwright test 01-load.spec.ts --headed
```


cd tests
npx playwright test cmic_test/01-load.spec.ts
