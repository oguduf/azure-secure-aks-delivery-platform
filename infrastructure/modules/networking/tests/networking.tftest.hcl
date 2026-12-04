mock_provider "azurerm" {}
run "network_plan" {
  command = plan
  variables {
    name                = "example"
    resource_group_name = "example"
    location            = "eastus"
    vnet_cidr           = "10.10.0.0/16"
    node_cidr           = "10.10.0.0/20"
    private_cidr        = "10.10.16.0/24"
    tags                = { Environment = "test" }
  }
  assert {
    condition     = azurerm_subnet.nodes.address_prefixes[0] != azurerm_subnet.private.address_prefixes[0]
    error_message = "Subnets must differ"
  }
}
