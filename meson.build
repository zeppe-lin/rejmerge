project(
  'rejmerge',
  version: '5.48.0',
  meson_version: '>=1.2.0',
)

prefix = get_option('prefix')
pkg_meta = {
  'PACKAGE_NAME': meson.project_name(),
  'PACKAGE_VERSION': meson.project_version(),
  'PACKAGE_STRING': meson.project_name() + ' ' + meson.project_version(),
  'PACKAGE_BUGREPORT': 'https://github.com/zeppe-lin/rejmerge/issues',
  'PACKAGE_URL': 'https://github.com/zeppe-lin/rejmerge',
}
install_paths = {
  'SYSCONFDIR': prefix / get_option('sysconfdir'),
  'SHAREDSTATEDIR': prefix / get_option('sharedstatedir'),
  'SBINDIR': prefix / get_option('sbindir'),
}

subdir('src')
subdir('man')
subdir('completion')
subdir('tests')
