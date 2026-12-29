// Package greet renders a greeting. One concern, one package.
package greet

import (
	"errors"
	"fmt"
	"strings"
)

// ErrEmptyName is returned when the name is blank; callers branch on it with
// errors.Is.
var ErrEmptyName = errors.New("greet: empty name")

// Render returns the greeting for name.
func Render(name string) (string, error) {
	name = strings.TrimSpace(name)
	if name == "" {
		return "", fmt.Errorf("render: %w", ErrEmptyName)
	}
	return "hello, " + name, nil
}
