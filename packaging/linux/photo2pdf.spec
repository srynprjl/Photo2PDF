# RPM spec for the prebuilt Linux bundle.
#
# build-rpm.sh stages /opt + /usr in a directory, then runs:
#   rpmbuild -bb --define '_sourcedir <stage>' --define '_appversion 1.0.0' ...
# so this spec never compiles anything; it only packages the staged tree.

%define debug_package %{nil}
%define __os_install_post %{nil}
%define _build_id_links none

Name:       photo2pdf
Version:    %{_appversion}
Release:    %{_apprelease}%{?dist}
Summary:    Turn photos into one PDF, and a PDF back into photos
License:    GPL-3.0-or-later
URL:        https://github.com/srynprjl/Photo2PDF
BuildArch:  x86_64
# Bundled libraries (libpdfium, the Flutter engine) resolve from /opt, so the
# automatic dependency generator has nothing useful to say here.
AutoReqProv: no
Requires:   gtk3
Requires:   glib2
Requires:   libstdc++
Requires:   zlib

%description
Photo2PDF is an offline photo-to-PDF converter. Pick photos, reorder them,
choose the page size, orientation, fit and compression, and save the PDF; it
also converts a PDF back into one JPEG per page.

%prep

%build

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}
cp -a %{_sourcedir}/root/. %{buildroot}/

%files
%license /usr/share/licenses/photo2pdf/LICENSE
/opt/photo2pdf
%{_bindir}/photo2pdf
%{_datadir}/applications/com.sysnefo.photo2pdf.desktop
%{_datadir}/icons/hicolor/*/apps/com.sysnefo.photo2pdf.png

%changelog
* Sun Nov 29 2026 Shreyan Parajuli <account@sysnefo.com> - %{version}-%{release}
- Package the 1.0.0 release.
