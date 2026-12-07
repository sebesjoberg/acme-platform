provider "azurerm" {
  subscription_id     = "dc655e51-3240-4693-89d5-02fe6b4ef61e"
  storage_use_azuread = true
  features {
    storage {
      data_plane_available = false
    }
  }
}
