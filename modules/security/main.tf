# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "main" {
  name                = "${var.resource_prefix}-law-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  
  tags = var.tags
}

# Log Analytics Solutions
resource "azurerm_log_analytics_solution" "vm_insights" {
  solution_name         = "VMInsights"
  location              = var.location
  resource_group_name   = var.resource_group_name
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  workspace_name        = azurerm_log_analytics_workspace.main.name
  
  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/VMInsights"
  }
  
  tags = var.tags
}

resource "azurerm_log_analytics_solution" "security" {
  solution_name         = "Security"
  location              = var.location
  resource_group_name   = var.resource_group_name
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  workspace_name        = azurerm_log_analytics_workspace.main.name
  
  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/Security"
  }
  
  tags = var.tags
}

resource "azurerm_log_analytics_solution" "updates" {
  solution_name         = "Updates"
  location              = var.location
  resource_group_name   = var.resource_group_name
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  workspace_name        = azurerm_log_analytics_workspace.main.name
  
  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/Updates"
  }
  
  tags = var.tags
}

# Microsoft Sentinel (if enabled)
resource "azurerm_sentinel_log_analytics_workspace_onboarding" "main" {
  count = var.enable_sentinel ? 1 : 0
  
  workspace_id = azurerm_log_analytics_workspace.main.id
}

# Data Collection Rule for VMs
resource "azurerm_monitor_data_collection_rule" "vm" {
  name                = "${var.resource_prefix}-dcr-vm-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  destinations {
    log_analytics {
      workspace_resource_id = azurerm_log_analytics_workspace.main.id
      name                  = "log-analytics"
    }
  }
  
  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Perf"]
    destinations = ["log-analytics"]
  }
  
  data_sources {
    syslog {
      streams = ["Microsoft-Syslog"]
      facility_names = [
        "auth",
        "authpriv",
        "cron",
        "daemon",
        "kern",
        "syslog",
        "user"
      ]
      log_levels = [
        "Debug",
        "Info",
        "Notice",
        "Warning",
        "Error",
        "Critical",
        "Alert",
        "Emergency"
      ]
      name = "syslog-datasource"
    }
    
    performance_counter {
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "Processor(*)\\% Processor Time",
        "Memory(*)\\Available MBytes",
        "LogicalDisk(*)\\% Free Space",
        "Network(*)\\Total Bytes"
      ]
      name = "perf-datasource"
    }
  }
  
  tags = var.tags
}

# Azure Policy Assignment - Require tags on resources
resource "azurerm_resource_group_policy_assignment" "require_tags" {
  name                 = "require-tags-${var.environment}"
  resource_group_id    = var.dev_rg_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
  
  parameters = jsonencode({
    tagName = {
      value = "Environment"
    }
  })
}

# Azure Policy Assignment - Deny public IPs in dev RG
resource "azurerm_resource_group_policy_assignment" "deny_public_ips" {
  name                 = "deny-public-ips-${var.environment}"
  resource_group_id    = var.dev_rg_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/6c112d4e-5bc7-47ae-a041-ea2d9dccd749"
}

# Azure Policy Assignment - Require encryption on storage accounts
resource "azurerm_resource_group_policy_assignment" "storage_encryption" {
  name                 = "storage-encryption-${var.environment}"
  resource_group_id    = var.dev_rg_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
}

# Microsoft Defender for Cloud - Servers (if enabled)
resource "azurerm_security_center_subscription_pricing" "servers" {
  count = var.enable_defender_for_servers ? 1 : 0
  
  tier          = "Standard"
  resource_type = "VirtualMachines"
}

# Microsoft Defender for Cloud - Storage
resource "azurerm_security_center_subscription_pricing" "storage" {
  count = var.enable_defender_for_servers ? 1 : 0
  
  tier          = "Standard"
  resource_type = "StorageAccounts"
}

# Security Center Contact
resource "azurerm_security_center_contact" "main" {
  count = var.enable_defender_for_servers ? 1 : 0
  
  name                = "default1"
  email               = var.security_contact_email
  phone               = var.security_contact_phone
  alert_notifications = true
  alerts_to_admins    = true
}

# Action Group for Alerts
resource "azurerm_monitor_action_group" "main" {
  name                = "${var.resource_prefix}-ag-${var.environment}"
  resource_group_name = var.resource_group_name
  short_name          = "devenv"
  
  email_receiver {
    name          = "admin-email"
    email_address = var.alert_email_address
  }
  
  tags = var.tags
}

# Metric Alert - High CPU Usage
resource "azurerm_monitor_metric_alert" "high_cpu" {
  name                = "${var.resource_prefix}-alert-high-cpu-${var.environment}"
  resource_group_name = var.resource_group_name
  scopes              = [var.dev_rg_id]
  description         = "Alert when CPU usage is high"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  
  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }
  
  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
  
  tags = var.tags
}

# Metric Alert - Low Disk Space
resource "azurerm_monitor_metric_alert" "low_disk" {
  name                = "${var.resource_prefix}-alert-low-disk-${var.environment}"
  resource_group_name = var.resource_group_name
  scopes              = [var.dev_rg_id]
  description         = "Alert when disk space is low"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  
  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 1073741824  # 1 GB in bytes
  }
  
  action {
    action_group_id = azurerm_monitor_action_group.main.id
  }
  
  tags = var.tags
}
