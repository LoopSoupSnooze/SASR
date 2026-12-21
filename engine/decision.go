// SPDX-License-Identifier: GPL-3.0-only
// Package engine contains an experimental, side-effect-free recovery policy.
// No storage or service adapters are implemented here.
package engine

type MountState uint8

const (
	MountUnknown MountState = iota
	MountIncorrect
	MountExpected
)

type Action string

const (
	Wait Action = "wait"
	Start Action = "start"
	Stop Action = "stop"
	Restart Action = "restart"
	Inspect Action = "inspect"
)

// Observation must be populated from fresh, independently verified probes.
// The zero value is intentionally safe and cannot request service changes.
type Observation struct {
	ConfigurationValid bool
	ServiceKnown       bool
	Running            bool
	RestartPolicySafe  bool
	ConfiguredBindValid bool
	ActualMount        MountState
	StorageReady       bool
	DeviceIdentityKnown bool
	SameDevice          bool
	Unhealthy           bool
}

type Decision struct {
	Action Action
	Reason string
}

// Decide proposes one action; a future adapter must revalidate prerequisites
// immediately before executing it, and verify the result afterwards.
func Decide(o Observation) Decision {
	if !o.ConfigurationValid || !o.ServiceKnown || !o.RestartPolicySafe {
		return Decision{Wait, "configuration or service state not safe"}
	}
	if o.Running {
		switch o.ActualMount {
		case MountIncorrect:
			return Decision{Stop, "incorrect live mount"}
		case MountExpected:
		default:
			return Decision{Wait, "live mount not verified"}
		}
	}
	if !o.StorageReady {
		return Decision{Wait, "storage not ready"}
	}
	if !o.Running {
		if !o.ConfiguredBindValid {
			return Decision{Wait, "configured mount not verified"}
		}
		return Decision{Start, "storage ready"}
	}
	if !o.DeviceIdentityKnown {
		return Decision{Wait, "device identity not verified"}
	}
	if !o.SameDevice {
		if !o.ConfiguredBindValid {
			return Decision{Wait, "configured mount not verified"}
		}
		return Decision{Restart, "storage identity changed"}
	}
	if o.Unhealthy {
		return Decision{Inspect, "unhealthy service; manual inspection advised"}
	}
	return Decision{Wait, "no recovery required"}
}
