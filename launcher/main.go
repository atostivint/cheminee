// burning-logs : lanceur autonome pour ordinateur.
// Il embarque la page Blood (index.html + cheminee.wasm) et l'ouvre dans le
// navigateur par défaut via un petit serveur local (127.0.0.1, port aléatoire).
package main

import (
	"embed"
	"flag"
	"fmt"
	"io/fs"
	"net"
	"net/http"
	"os"
	"os/exec"
	"os/signal"
	"runtime"
	"syscall"
	"time"
)

//go:embed site
var site embed.FS

func openBrowser(url string) error {
	var cmd *exec.Cmd
	switch runtime.GOOS {
	case "windows":
		cmd = exec.Command("rundll32", "url.dll,FileProtocolHandler", url)
	case "darwin":
		cmd = exec.Command("open", url)
	default:
		if _, err := exec.LookPath("xdg-open"); err == nil {
			cmd = exec.Command("xdg-open", url)
		} else if runtime.GOOS == "freebsd" {
			cmd = exec.Command("open", url)
		} else {
			return fmt.Errorf("xdg-open introuvable")
		}
	}
	return cmd.Start()
}

func isSSH() bool {
	return os.Getenv("SSH_CONNECTION") != "" || os.Getenv("SSH_CLIENT") != "" || os.Getenv("SSH_TTY") != ""
}

func hasDisplay() bool {
	if runtime.GOOS == "windows" || runtime.GOOS == "darwin" {
		return true
	}
	return os.Getenv("DISPLAY") != "" || os.Getenv("WAYLAND_DISPLAY") != ""
}

func main() {
	port := flag.Int("port", 0, "port local (0 = port libre automatique)")
	noOpen := flag.Bool("no-open", false, "ne pas ouvrir le navigateur")
	flag.Parse()

	sub, err := fs.Sub(site, "site")
	if err != nil {
		fmt.Println("erreur interne :", err)
		os.Exit(1)
	}
	ln, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", *port))
	if err != nil {
		fmt.Println("impossible de démarrer le serveur local :", err)
		os.Exit(1)
	}
	url := "http://" + ln.Addr().String() + "/"
	mux := http.NewServeMux()
	mux.Handle("/", http.FileServer(http.FS(sub)))
	srv := &http.Server{Handler: mux}
	go func() { _ = srv.Serve(ln) }()

	fmt.Println("Burning Logs - le feu de logs")
	fmt.Println("Adresse locale :", url)
	fmt.Println("Laissez cette fenetre ouverte ; Ctrl+C pour quitter.")
	ssh := isSSH()
	headless := !hasDisplay()
	// En SSH ou sans affichage (serveur, conteneur), on n'essaie pas d'ouvrir un
	// navigateur : on affiche l'adresse et, en SSH, la commande de tunnel a copier.
	if *noOpen || ssh || headless {
		if ssh {
			port := ln.Addr().(*net.TCPAddr).Port
			fmt.Println()
			fmt.Println("Session SSH detectee : aucun navigateur n'est ouvert sur cette machine.")
			fmt.Println("Pour voir la page depuis ta machine locale, cree un tunnel :")
			fmt.Printf("    ssh -L %d:127.0.0.1:%d <utilisateur>@<cette-machine>\n", port, port)
			fmt.Printf("puis ouvre http://127.0.0.1:%d/ dans ton navigateur.\n", port)
		} else if headless && !*noOpen {
			fmt.Println()
			fmt.Println("Aucun affichage detecte (pas de DISPLAY/WAYLAND) : ouvre l'adresse ci-dessus depuis un navigateur.")
		}
	} else {
		time.Sleep(200 * time.Millisecond)
		if err := openBrowser(url); err != nil {
			fmt.Println("Impossible d'ouvrir le navigateur automatiquement : ouvrez l'adresse ci-dessus a la main.")
		}
	}
	ch := make(chan os.Signal, 1)
	signal.Notify(ch, os.Interrupt, syscall.SIGTERM)
	<-ch
	_ = srv.Close()
}
