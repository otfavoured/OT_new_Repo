terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "OT-RG"
    storage_account_name = "ottfteststate01"
    container_name       = "tfstate"
    key                  = "hub-spoke.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
}


# ---------------------------------------------------
# EXISTING RESOURCE GROUP
# ---------------------------------------------------

data "azurerm_resource_group" "ot_rg" {
  name = "OT-RG"
}

# ---------------------------------------------------
# HUB VNET
# ---------------------------------------------------

resource "azurerm_virtual_network" "hub" {
  name                = "vnet-hub"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name

  address_space = [
    "10.0.0.0/16"
  ]

  tags = {
    environment = "lab"
    network     = "hub"
  }
}

resource "azurerm_subnet" "hub_shared" {
  name                 = "snet-shared-services"
  resource_group_name  = data.azurerm_resource_group.ot_rg.name
  virtual_network_name = azurerm_virtual_network.hub.name

  address_prefixes = [
    "10.0.1.0/24"
  ]
}

# ---------------------------------------------------
# SPOKE 1
# ---------------------------------------------------

resource "azurerm_virtual_network" "spoke1" {
  name                = "vnet-spoke1"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name

  address_space = [
    "10.1.0.0/16"
  ]

  tags = {
    environment = "lab"
    network     = "spoke"
  }
}

resource "azurerm_subnet" "spoke1_workload" {
  name                 = "snet-workload"
  resource_group_name  = data.azurerm_resource_group.ot_rg.name
  virtual_network_name = azurerm_virtual_network.spoke1.name

  address_prefixes = [
    "10.1.1.0/24"
  ]
}

# ---------------------------------------------------
# SPOKE 2
# ---------------------------------------------------

resource "azurerm_virtual_network" "spoke2" {
  name                = "vnet-spoke2"
  location            = data.azurerm_resource_group.ot_rg.location
  resource_group_name = data.azurerm_resource_group.ot_rg.name

  address_space = [
    "10.2.0.0/16"
  ]

  tags = {
    environment = "lab"
    network     = "spoke"
  }
}

resource "azurerm_subnet" "spoke2_workload" {
  name                 = "snet-workload"
  resource_group_name  = data.azurerm_resource_group.ot_rg.name
  virtual_network_name = azurerm_virtual_network.spoke2.name

  address_prefixes = [
    "10.2.1.0/24"
  ]
}

# ---------------------------------------------------
# HUB <-> SPOKE 1 PEERING
# ---------------------------------------------------

resource "azurerm_virtual_network_peering" "hub_to_spoke1" {
  name                      = "peer-hub-to-spoke1"
  resource_group_name       = data.azurerm_resource_group.ot_rg.name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke1.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "spoke1_to_hub" {
  name                      = "peer-spoke1-to-hub"
  resource_group_name       = data.azurerm_resource_group.ot_rg.name
  virtual_network_name      = azurerm_virtual_network.spoke1.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

# ---------------------------------------------------
# HUB <-> SPOKE 2 PEERING
# ---------------------------------------------------

resource "azurerm_virtual_network_peering" "hub_to_spoke2" {
  name                      = "peer-hub-to-spoke2"
  resource_group_name       = data.azurerm_resource_group.ot_rg.name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.spoke2.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "spoke2_to_hub" {
  name                      = "peer-spoke2-to-hub"
  resource_group_name       = data.azurerm_resource_group.ot_rg.name
  virtual_network_name      = azurerm_virtual_network.spoke2.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

# ---------------------------------------------------
# PRIVATE DNS ZONE
# ---------------------------------------------------

resource "azurerm_private_dns_zone" "internal" {
  name                = "otfavoured.internal"
  resource_group_name = data.azurerm_resource_group.ot_rg.name
}

# ---------------------------------------------------
# LINK PRIVATE DNS ZONE TO HUB
# ---------------------------------------------------

resource "azurerm_private_dns_zone_virtual_network_link" "hub_dns_link" {
  name                  = "hub-dns-link"
  resource_group_name   = data.azurerm_resource_group.ot_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.internal.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  registration_enabled  = true
}

# ---------------------------------------------------
# LINK SPOKES TO PRIVATE DNS ZONE
# ---------------------------------------------------

resource "azurerm_private_dns_zone_virtual_network_link" "spoke1_dns_link" {
  name                  = "spoke1-dns-link"
  resource_group_name   = data.azurerm_resource_group.ot_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.internal.name
  virtual_network_id    = azurerm_virtual_network.spoke1.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "spoke2_dns_link" {
  name                  = "spoke2-dns-link"
  resource_group_name   = data.azurerm_resource_group.ot_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.internal.name
  virtual_network_id    = azurerm_virtual_network.spoke2.id
  registration_enabled  = false
}