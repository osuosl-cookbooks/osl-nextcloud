# osl-nextcloud CHANGELOG

This file is used to list changes made in each version of the osl-nextcloud cookbook.

4.0.2 (2026-12-10)
------------------
- Keep SELinux relabels from timing out chef runs

4.0.1 (2026-10-09)
------------------
- Give Nextcloud's php-fpm the web-only MySQL read timeout

4.0.0 (2026-09-25)
------------------
- Run the Nextcloud cache on a valkey@nextcloud instance

3.2.0 (2026-08-18)
------------------
- Add behind_loadbalancer property to pin overwriteprotocol

3.1.3 (2026-08-07)
------------------
- Fix trusted_domains idempotency on first converge

3.1.2 (2026-06-24)
------------------
- Fix htaccess ownership on already-deployed instances

3.1.1 (2026-06-24)
------------------
- Enable pretty URLs (drop /index.php/ from links)

3.1.0 (2026-06-03)
------------------
- Add configurable redis/valkey port

3.0.0 (2026-06-02)
------------------
- Add Nextcloud migration support and major-version upgrade staging

2.10.0 (2026-06-02)
-------------------
- Nextcloud 33 upgrade

2.9.2 (2026-04-30)
------------------
- Re-run db:add-missing-* after app state changes

2.9.1 (2026-04-30)
------------------
- Persist user-installed apps across Nextcloud upgrades

2.9.0 (2026-04-16)
------------------
- Nextcloud 32 upgrade

2.8.0 (2025-09-23)
------------------
- Add support for AlmaLinux 10

2.7.0 (2025-07-11)
------------------
- Add extra_config property to resource

2.6.0 (2025-05-02)
------------------
- Upgrade to Nextcloud 31

2.5.2 (2025-04-16)
------------------
- Fix URL that shows up in activity notifications

2.5.1 (2024-12-06)
------------------
- Gracefully exit if tarball doesn't exist on mirror

2.5.0 (2024-11-19)
------------------
- Adding AlmaLinux 9 Support

2.4.1 (2024-11-13)
------------------
- Update to using pecl-redis6 package

2.4.0 (2024-11-12)
------------------
- Update to NextCloud 30

2.3.1 (2024-10-09)
------------------
- Run MIME type migrations during upgrades

2.3.0 (2024-08-30)
------------------
- Add properties to install/disable NextCloud Apps

2.2.0 (2024-07-02)
------------------
- Use osl-php Resources

2.1.3 (2024-06-12)
------------------
- Update to Nextcloud 29

2.1.2 (2024-05-16)
------------------
- Test Kitchen Config Refactor

2.1.1 (2024-03-25)
------------------
- Restart php-fpm before upgrading

2.1.0 (2024-03-12)
------------------
- Automatically install latest patch release

2.0.5 (2024-02-15)
------------------
- Bump nextcloud to 28.0.2

2.0.4 (2024-02-15)
------------------
- Bump nextcloud to 27.1.6

2.0.3 (2024-02-14)
------------------
- Bump nextcloud to 26.0.11

2.0.2 (2023-07-27)
------------------
- Bump nextcloud to 26.0.4

2.0.1 (2023-06-22)
------------------
- Actually use database_host parameter

2.0.0 (2023-05-23)
------------------
- Refactor to use tarball installation method

1.1.0 (2023-02-24)
------------------
- Added sensitive property

1.0.0 (2023-02-21)
------------------
- Initial nextcloud resource

## 0.1.0

- Initial release
