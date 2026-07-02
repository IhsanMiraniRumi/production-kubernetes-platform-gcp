package cmd

import (
	"context"

	"github.com/spf13/cobra"

	"github.com/ihsanmiranirumi/devops-task/backend/pkg/server"
)

var ServeCmd = &cobra.Command{
	Use:   "serve",
	Short: "Start HTTP server",
	RunE: func(cmd *cobra.Command, args []string) error {
		return server.Run(context.Background())
	},
}
