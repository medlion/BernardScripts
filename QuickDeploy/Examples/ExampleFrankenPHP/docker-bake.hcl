# <PROJECT> = the project name used for the image tag, <PATH/TO/PROJECT/FILES> = the project's source checkout
# Single-image project (e.g. FrankenPHP/Octane): the project's own Dockerfile builds the app, assets included.
group "default" {
  targets = ["<PROJECT>"]
}

target "<PROJECT>" {
  context    = "<PATH/TO/PROJECT/FILES>"
  dockerfile = "Dockerfile"
  target     = "production"
  tags       = ["<PROJECT>:app"]
}
