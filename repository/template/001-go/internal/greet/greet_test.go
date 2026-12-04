package greet

import (
	"errors"
	"flag"
	"os"
	"path/filepath"
	"testing"
)

// -update regenerates the golden files; committed goldens are the spec (§11).
var update = flag.Bool("update", false, "update golden files")

func TestRender(t *testing.T) {
	t.Parallel()
	cases := []struct {
		name    string
		in      string
		wantErr error
	}{
		{name: "plain", in: "ada"},
		{name: "trimmed", in: "  ada  "},
		{name: "empty", in: "   ", wantErr: ErrEmptyName},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			got, err := Render(tc.in)
			if !errors.Is(err, tc.wantErr) {
				t.Fatalf("Render(%q) error = %v, want %v", tc.in, err, tc.wantErr)
			}
			if tc.wantErr != nil {
				return
			}
			golden := filepath.Join("testdata", tc.name+".golden")
			if *update {
				if werr := os.WriteFile(golden, []byte(got), 0o600); werr != nil {
					t.Fatal(werr)
				}
			}
			want, rerr := os.ReadFile(golden)
			if rerr != nil {
				t.Fatal(rerr)
			}
			if got != string(want) {
				t.Errorf("Render(%q) = %q, want %q", tc.in, got, want)
			}
		})
	}
}
