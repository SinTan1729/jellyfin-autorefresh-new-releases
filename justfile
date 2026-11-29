prefix := "/usr/local"
pkgname := "jellyfin-autorefresh"
git_version := `git describe --tags --abbrev=0`

build:
    go build -ldflags="-s -w -X 'main.Version={{ git_version }}'" -o {{ pkgname }}

install: build
    install -Dm755 {{ pkgname }} "{{ "$DESTDIR" }}{{ prefix }}/bin/{{ pkgname }}"
    install -Dm644 {{ pkgname }}.1 "{{ "$DESTDIR" }}{{ prefix }}/man/man1/{{ pkgname }}.1"

uninstall:
    rm -f "{{ "$DESTDIR" }}{{ prefix }}/bin/{{ pkgname }}"
    rm -f "{{ "$DESTDIR" }}{{ prefix }}/man/man1/{{ pkgname }}.1"

build-all:
    GOOS=linux GOARCH=amd64 go build -ldflags="-s -w -X 'main.Version={{ git_version }}'" -o {{ pkgname }}-amd64
    GOOS=linux GOARCH=arm64 go build -ldflags="-s -w -X 'main.Version={{ git_version }}'" -o {{ pkgname }}-arm64

aur: build-all
    tar --transform 's/.*\///g' -czf "{{ pkgname }}-{{ git_version }}-amd64-linux.tar.gz" {{ pkgname }}-amd64 {{ pkgname }}.1
    tar --transform 's/.*\///g' -czf "{{ pkgname }}-{{ git_version }}-arm64-linux.tar.gz" {{ pkgname }}-arm64 {{ pkgname }}.1

clean:
    rm -f "{{ pkgname }}"
    rm -f "{{ pkgname }}-amd64"
    rm -f "{{ pkgname }}-arm64"
    rm -f {{ pkgname }}*.tar.gz

gh_token := `cat ~/.config/github_token`
release: aur
    gh release create "{{ git_version }}" --notes "$(git-cliff --latest --github-token {{ gh_token }})" "{{ pkgname }}-*.tar.gz"
    just clean
