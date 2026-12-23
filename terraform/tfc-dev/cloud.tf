terraform {
  cloud {
    organization = "Ahead"

    workspaces {
      name = "valley-functions-dev"
    }
  }
}
