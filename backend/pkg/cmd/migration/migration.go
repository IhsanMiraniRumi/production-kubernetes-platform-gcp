package migration

import (
	"fmt"

	"github.com/golang-migrate/migrate/v4"
	_ "github.com/golang-migrate/migrate/v4/database/postgres"
	_ "github.com/golang-migrate/migrate/v4/source/file"

	"github.com/spf13/cobra"

	"github.com/ihsanmiranirumi/devops-task/backend/pkg/config"
)

var MigrationCmd = &cobra.Command{
	Use:   "migration",
	Short: "Database migration commands",
	Long:  "Run database schema migrations",
}

var UpCmd = &cobra.Command{
	Use:   "up",
	Short: "Apply all pending migrations",
	RunE: func(cmd *cobra.Command, args []string) error {

		cfg := config.Get()

		m, err := migrate.New(
			cfg.Migration.Path,
			cfg.MigrationDSN(),
		)
		if err != nil {
			return err
		}
		defer func() {
			srcErr, dbErr := m.Close()
			if srcErr != nil {
				fmt.Println(srcErr)
			}
			if dbErr != nil {
				fmt.Println(dbErr)
			}
		}()

		if err := m.Up(); err != nil && err != migrate.ErrNoChange {
			return err
		}

		fmt.Println("Migration completed successfully.")

		return nil
	},
}

var DownCmd = &cobra.Command{
	Use:   "down",
	Short: "Rollback the latest migration",
	RunE: func(cmd *cobra.Command, args []string) error {

		cfg := config.Get()

		m, err := migrate.New(
			cfg.Migration.Path,
			cfg.MigrationDSN(),
		)
		if err != nil {
			return err
		}
		defer func() {
			srcErr, dbErr := m.Close()
			if srcErr != nil {
				fmt.Println(srcErr)
			}
			if dbErr != nil {
				fmt.Println(dbErr)
			}
		}()

		return m.Steps(-1)
	},
}

func init() {
	MigrationCmd.AddCommand(UpCmd)
	MigrationCmd.AddCommand(DownCmd)
}
