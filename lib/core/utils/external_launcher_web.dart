// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

/// Opens external HTTPS URLs in a new tab and `tel:` links via native dialer on Web.
void launchExternalLink(String url) {
  if (url.startsWith('tel:')) {
    html.AnchorElement(href: url).click();
    return;
  }
  html.window.open(url, '_blank', 'noopener,noreferrer');
}

/// Normalizes an Egyptian local phone number (e.g. 01101179922) to +201101179922.
String toEgyptIntlPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('20')) return digits;
  if (digits.startsWith('0')) return '2$digits';
  return '20$digits';
}

void launchPhoneDialer(String phone) {
  final intl = toEgyptIntlPhone(phone);
  launchExternalLink('tel:+$intl');
}

void launchWhatsAppChat(String phone) {
  final intl = toEgyptIntlPhone(phone);
  launchExternalLink('https://wa.me/$intl');
}
