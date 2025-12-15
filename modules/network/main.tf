# Hub Virtual Network
resource "azurerm_virtual_network" "hub" {
  name                = "${var.resource_prefix}-vnet-hub-${var.environment}"
  location            = var.location
  resource_group_name = var.hub_rg_name
  address_space       = var.hub_vnet_address_space
  
  tags = merge(var.tags, {
    NetworkType = "Hub"
  })
}

# Dev Virtual Network
resource "azurerm_virtual_network" "dev" {
  name                = "${var.resource_prefix}-vnet-dev-${var.environment}"
  location            = var.location
  resource_group_name = var.dev_rg_name
  address_space       = var.dev_vnet_address_space
  
  tags = merge(var.tags, {
    NetworkType = "Spoke-Dev"
  })
}

# Hub-to-Dev VNet Peering
resource "azurerm_virtual_network_peering" "hub_to_dev" {
  name                      = "peer-hub-to-dev"
  resource_group_name       = var.hub_rg_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.dev.id
  
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
}

# Dev-to-Hub VNet Peering
resource "azurerm_virtual_network_peering" "dev_to_hub" {
  name                      = "peer-dev-to-hub"
  resource_group_name       = var.dev_rg_name
  virtual_network_name      = azurerm_virtual_network.dev.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
}

# Azure Bastion Subnet (must be named AzureBastionSubnet)
resource "azurerm_subnet" "bastion" {
  count = var.enable_bastion ? 1 : 0
  
  name                 = "AzureBastionSubnet"
  resource_group_name  = var.hub_rg_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_bastion_subnet_prefix]
}

# Azure Firewall Subnet (optional)
resource "azurerm_subnet" "firewall" {
  count = var.enable_firewall ? 1 : 0
  
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.hub_rg_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.hub_firewall_subnet_prefix]
}

# Dev Compute Subnet
resource "azurerm_subnet" "dev_compute" {
  name                 = "${var.resource_prefix}-snet-compute-${var.environment}"
  resource_group_name  = var.dev_rg_name
  virtual_network_name = azurerm_virtual_network.dev.name
  address_prefixes     = [var.dev_compute_subnet_prefix]
}

# Dev Private Endpoints Subnet
resource "azurerm_subnet" "dev_endpoints" {
  name                 = "${var.resource_prefix}-snet-endpoints-${var.environment}"
  resource_group_name  = var.dev_rg_name
  virtual_network_name = azurerm_virtual_network.dev.name
  address_prefixes     = [var.dev_endpoints_subnet_prefix]
}

# Network Security Group for Compute Subnet
resource "azurerm_network_security_group" "dev_compute" {
  name                = "${var.resource_prefix}-nsg-compute-${var.environment}"
  location            = var.location
  resource_group_name = var.dev_rg_name
  
  tags = var.tags
}

# NSG Rules for Compute Subnet
resource "azurerm_network_security_rule" "allow_ssh_from_bastion" {
  count = var.enable_bastion ? 1 : 0
  
  name                        = "AllowSSHFromBastion"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.hub_bastion_subnet_prefix
  destination_address_prefix  = "*"
  resource_group_name         = var.dev_rg_name
  network_security_group_name = azurerm_network_security_group.dev_compute.name
}

resource "azurerm_network_security_rule" "allow_vnet_inbound" {
  name                        = "AllowVNetInbound"
  priority                    = 200
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = var.dev_rg_name
  network_security_group_name = azurerm_network_security_group.dev_compute.name
}

resource "azurerm_network_security_rule" "allow_internet_outbound" {
  name                        = "AllowInternetOutbound"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "Internet"
  resource_group_name         = var.dev_rg_name
  network_security_group_name = azurerm_network_security_group.dev_compute.name
}

resource "azurerm_network_security_rule" "deny_all_inbound" {
  name                        = "DenyAllInbound"
  priority                    = 4096
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.dev_rg_name
  network_security_group_name = azurerm_network_security_group.dev_compute.name
}

# Associate NSG with Compute Subnet
resource "azurerm_subnet_network_security_group_association" "dev_compute" {
  subnet_id                 = azurerm_subnet.dev_compute.id
  network_security_group_id = azurerm_network_security_group.dev_compute.id
}

# Network Security Group for Endpoints Subnet
resource "azurerm_network_security_group" "dev_endpoints" {
  name                = "${var.resource_prefix}-nsg-endpoints-${var.environment}"
  location            = var.location
  resource_group_name = var.dev_rg_name
  
  tags = var.tags
}

# Associate NSG with Endpoints Subnet
resource "azurerm_subnet_network_security_group_association" "dev_endpoints" {
  subnet_id                 = azurerm_subnet.dev_endpoints.id
  network_security_group_id = azurerm_network_security_group.dev_endpoints.id
}

# Public IP for Azure Bastion
resource "azurerm_public_ip" "bastion" {
  count = var.enable_bastion ? 1 : 0
  
  name                = "${var.resource_prefix}-pip-bastion-${var.environment}"
  location            = var.location
  resource_group_name = var.hub_rg_name
  allocation_method   = "Static"
  sku                 = "Standard"
  
  tags = var.tags
}

# Azure Bastion Host
resource "azurerm_bastion_host" "main" {
  count = var.enable_bastion ? 1 : 0
  
  name                = "${var.resource_prefix}-bastion-${var.environment}"
  location            = var.location
  resource_group_name = var.hub_rg_name
  
  sku = "Standard"
  
  tunneling_enabled       = true
  file_copy_enabled      = true
  shareable_link_enabled = false
  ip_connect_enabled     = true
  
  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = azurerm_subnet.bastion[0].id
    public_ip_address_id = azurerm_public_ip.bastion[0].id
  }
  
  tags = var.tags
}

# Private DNS Zone for Azure Files
resource "azurerm_private_dns_zone" "file" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = var.dev_rg_name
  
  tags = var.tags
}

# Link Private DNS Zone to Dev VNet
resource "azurerm_private_dns_zone_virtual_network_link" "file_dev" {
  name                  = "file-dns-link-dev"
  resource_group_name   = var.dev_rg_name
  private_dns_zone_name = azurerm_private_dns_zone.file.name
  virtual_network_id    = azurerm_virtual_network.dev.id
  registration_enabled  = false
  
  tags = var.tags
}

# Link Private DNS Zone to Hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "file_hub" {
  name                  = "file-dns-link-hub"
  resource_group_name   = var.dev_rg_name
  private_dns_zone_name = azurerm_private_dns_zone.file.name
  virtual_network_id    = azurerm_virtual_network.hub.id
  registration_enabled  = false
  
  tags = var.tags
}
