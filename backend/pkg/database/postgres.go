package database

import (
	"github.com/ihsanmiranirumi/devops-task/backend/pkg/config"
	"github.com/sirupsen/logrus"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
)

func NewPostgres(cfg *config.Config) (*gorm.DB, error) {

	db, err := gorm.Open(postgres.Open(cfg.DSN()), &gorm.Config{})
	if err != nil {
		return nil, err
	}
	logrus.Infof(
		"Connected to PostgreSQL (%s:%d/%s)",
		cfg.Database.Host,
		cfg.Database.Port,
		cfg.Database.Name,
	)

	return db, nil
}
