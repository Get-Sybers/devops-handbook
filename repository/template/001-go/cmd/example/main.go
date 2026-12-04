// Command example is a thin wrapper: it parses flags, calls the package that
// does the work, and maps the result to an exit code (go-standards §3).
package main

import (
	"flag"
	"fmt"
	"os"

	"github.com/get-sybers/example/internal/greet"
)

func main() {
	name := flag.String("name", "world", "who to greet")
	flag.Parse()

	msg, err := greet.Render(*name)
	if err != nil {
		fmt.Fprintln(os.Stderr, "example:", err)
		os.Exit(1)
	}
	fmt.Println(msg)
}
