let
  listing = "eza --color auto --group-directories-first";
in
{
  ".." = "cd ..";
  k = "kubectl";
  gst = "git status";
  watch = "viddy";

  eza = listing;
  ls = listing;
  ll = "${listing} -l";
  la = "${listing} -a";
  lt = "${listing} --tree";
  lla = "${listing} -la";
}
