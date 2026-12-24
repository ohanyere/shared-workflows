package main
import rego.v1

deny contains "missing owner" if {
  not input.metadata.labels.owner
}
