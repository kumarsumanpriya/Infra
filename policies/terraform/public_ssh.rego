package main

open_sources := {"*", "internet", "0.0.0.0/0", "::/0"}

deny[msg] {
	resource := input.resource_changes[_]
	resource.type == "azurerm_network_security_rule"
	after := resource.change.after
	is_object(after)
	after.direction == "Inbound"
	after.access == "Allow"
	ssh_port(after)
	public_source(after)
	msg := sprintf("SSH must not be allowed from all public sources: %s", [resource.address])
}

ssh_port(after) {
	after.destination_port_range == "22"
}

ssh_port(after) {
	after.destination_port_ranges[_] == "22"
}

ssh_port(after) {
	range := split(after.destination_port_range, "-")
	count(range) == 2
	regex.match("^[0-9]+-[0-9]+$", after.destination_port_range)
	to_number(range[0]) <= 22
	to_number(range[1]) >= 22
}

public_source(after) {
	source := lower(after.source_address_prefix)
	open_sources[source]
}

public_source(after) {
	source := lower(after.source_address_prefixes[_])
	open_sources[source]
}
