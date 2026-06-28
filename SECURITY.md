# Security Policy

## Supported version

Security fixes are applied to the latest version on the `main` branch.

## Reporting

Do not open a public issue for a vulnerability involving data exposure, authentication bypass, or secret leakage. Contact the repository owner privately through the GitHub profile.

## Repository rules

Never commit:

- Android keystores or `key.properties`
- Apple certificates, private keys, or provisioning profiles
- local SDK paths
- production credentials
- exported user databases

## Local data

The application uses SQLCipher and stores its generated database key through `flutter_secure_storage`. This improves local confidentiality but does not replace device-level security or a formal security audit.
