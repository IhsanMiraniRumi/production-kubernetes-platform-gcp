package cmd

import (
	"os"

	"github.com/ihsanmiranirumi/devops-task/backend/pkg/cmd/migration"
	"github.com/sirupsen/logrus"
	"github.com/spf13/cobra"
	"github.com/spf13/viper"

	"github.com/ihsanmiranirumi/devops-task/backend/pkg/config"
)

var (
	cfgFile string
	verbose bool

	rootCmd = &cobra.Command{
		Use:   "backend",
		Short: "Backend Service",
		Long:  "Backend Service",
	}
)

func init() {
	cobra.OnInitialize(InitConfig)

	rootCmd.AddCommand(ServeCmd)
	rootCmd.AddCommand(migration.MigrationCmd)

	rootCmd.PersistentFlags().StringVar(
		&cfgFile,
		"config",
		"config.yml",
		"configuration file",
	)

	rootCmd.PersistentFlags().BoolVarP(
		&verbose,
		"verbose",
		"v",
		false,
		"verbose logging",
	)

	_ = viper.BindPFlag(
		"verbose",
		rootCmd.PersistentFlags().Lookup("verbose"),
	)
}

func Execute() {
	if err := rootCmd.Execute(); err != nil {
		os.Exit(1)
	}
}

func InitConfig() {

	if err := config.Init(cfgFile); err != nil {
		logrus.Fatalf("failed to load config: %v", err)
	}

	if verbose {
		logrus.SetLevel(logrus.DebugLevel)
	} else {
		logrus.SetLevel(logrus.InfoLevel)
	}

	logrus.SetFormatter(&logrus.JSONFormatter{})
}
