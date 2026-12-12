package main

import (
	"fmt"
	"log"
	"net/http"
)

func handler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("/", func(w http.ResponseWriter, _ *http.Request) {
		_, _ = fmt.Fprint(w, "Hello, World!")
	})
	return mux
}

func main() {
	const addr = ":8080"
	log.Printf("Listening on %s", addr)
	if err := http.ListenAndServe(addr, handler()); err != nil {
		log.Fatal(err)
	}
}
