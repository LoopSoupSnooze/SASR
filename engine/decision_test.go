// SPDX-License-Identifier: GPL-3.0-only
package engine

import "testing"

func TestDecide(t *testing.T) {
	ready := Observation{
		ConfigurationValid: true, ServiceKnown: true, RestartPolicySafe: true,
		ConfiguredBindValid: true, StorageReady: true, ActualMount: MountExpected,
		DeviceIdentityKnown: true, SameDevice: true,
	}
	tests := []struct {
		name string
		edit func(*Observation)
		want Action
	}{
		{"start", func(o *Observation) {}, Start},
		{"invalid configuration", func(o *Observation) { o.ConfigurationValid = false }, Wait},
		{"unknown service", func(o *Observation) { o.ServiceKnown = false }, Wait},
		{"unsafe restart policy", func(o *Observation) { o.RestartPolicySafe = false }, Wait},
		{"missing storage", func(o *Observation) { o.StorageReady = false }, Wait},
		{"wrong configured bind", func(o *Observation) { o.ConfiguredBindValid = false }, Wait},
		{"incorrect live mount", func(o *Observation) { o.Running = true; o.ActualMount = MountIncorrect }, Stop},
		{"unknown live mount", func(o *Observation) { o.Running = true; o.ActualMount = MountUnknown }, Wait},
		{"NAS interruption", func(o *Observation) { o.Running = true; o.StorageReady = false }, Wait},
		{"healthy running", func(o *Observation) { o.Running = true }, Wait},
		{"unknown device identity", func(o *Observation) { o.Running = true; o.DeviceIdentityKnown = false }, Wait},
		{"stale device", func(o *Observation) { o.Running = true; o.SameDevice = false }, Restart},
		{"unsafe stale device", func(o *Observation) { o.Running = true; o.SameDevice = false; o.ConfiguredBindValid = false }, Wait},
		{"unhealthy advisory", func(o *Observation) { o.Running = true; o.Unhealthy = true }, Inspect},
	}
	if got := Decide(Observation{}).Action; got != Wait {
		t.Fatalf("zero value: got %s", got)
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			o := ready
			tt.edit(&o)
			if got := Decide(o).Action; got != tt.want {
				t.Fatalf("got %s, want %s", got, tt.want)
			}
		})
	}
}
