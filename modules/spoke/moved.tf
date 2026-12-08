moved {
  from = azurerm_virtual_network.spoke1
  to   = module.spoke1.azurerm_virtual_network.this
}

moved {
  from = azurerm_subnet.spoke1_workload
  to   = module.spoke1.azurerm_subnet.this
}

moved {
  from = azurerm_virtual_network.spoke2
  to   = module.spoke2.azurerm_virtual_network.this
}

moved {
  from = azurerm_subnet.spoke2_workload
  to   = module.spoke2.azurerm_subnet.this
}