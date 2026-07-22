import 'dart:html' as html;

Future<bool> downloadImage(String url) async {
  html.AnchorElement(href: url)
    ..download = 'wallpaper.jpg'
    ..target = '_blank'
    ..click();
  return true;
}
