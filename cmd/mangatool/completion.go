package main

import (
	_ "embed"
	"errors"
	"fmt"
	"io"
)

//go:embed completion.bash
var bashCompletion string

//go:embed completion.zsh
var zshCompletion string

const completionCommands = `_mangatool_command_descriptions() {
    subcommands=(
        'convert:画像形式を一括変換'
        'crop:全ページを共通の枠で切り取る'
        'append:指定ページと次のページを見開きに結合'
        'append-all:自然順で2ページずつ見開きに結合'
        'split:見開きを左右に分割'
        'split-all:見開き名（左-右）の画像を一括で分割'
        'rename:自然順に画像を連番でリネーム'
        'completion:タブ補完スクリプトを表示'
        'help:使い方を表示'
        'version:バージョンを表示'
        '--help:使い方を表示'
        '--version:バージョンを表示'
    )
}

`

func writeCompletion(args []string, out io.Writer) error {
	if len(args) != 1 {
		return errors.New("使い方: mangatool completion <bash|zsh>")
	}
	var script string
	switch args[0] {
	case "bash":
		script = bashCompletion
	case "zsh":
		script = zshCompletion
	default:
		return fmt.Errorf("補完に対応するシェルは bash と zsh です: %q", args[0])
	}
	_, err := io.WriteString(out, completionCommands+script)
	return err
}
