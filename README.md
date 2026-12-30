# E-Cell website

Live: https://e-cell-tec.web.app

## Console madhe ekdach (console.firebase.google.com/project/e-cell-tec)
1. Authentication → Get started → Google → Enable.
2. Firestore Database → Create database → `asia-south1` → production mode.
3. Firestore → Start collection `adminEmails` → Document ID = tumcha Gmail (lowercase) → field `role` = `superadmin`.

## Deploy (GitHub Codespaces)
Zip repo madhe upload kara, mg:

    unzip -o ecell-final.zip && bash deploy.sh

Login veli link ughda, Google account nivda, code terminal madhe paste kara.

## Pudhe badal kelyavar
    bash deploy.sh

## Site ughadlyavar
Sign in → Admin → Add demo data.
