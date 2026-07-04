package config

import (
	"fmt"
	"os"
	"strconv"

	"github.com/sirupsen/logrus"
	"github.com/spf13/viper"
)

var cfg Config

type Config struct {
	Server    ServerConfig    `mapstructure:"server"`
	Database  DatabaseConfig  `mapstructure:"database"`
	Migration MigrationConfig `mapstructure:"migration"`
}

type ServerConfig struct {
	Port int    `mapstructure:"port"`
	Mode string `mapstructure:"mode"`
}

type DatabaseConfig struct {
	Host     string `mapstructure:"host"`
	Port     int    `mapstructure:"port"`
	User     string `mapstructure:"user"`
	Password string `mapstructure:"password"`
	Name     string `mapstructure:"name"`
	SSLMode  string `mapstructure:"sslmode"`
}

type MigrationConfig struct {
	Path string `mapstructure:"path"`
}

func Init(configFile string) error {
	viper.SetConfigFile(configFile)

	if err := viper.ReadInConfig(); err != nil {
		return err
	}

	logrus.Infof("Configuration loaded successfully from %s", viper.ConfigFileUsed())

	if err := viper.Unmarshal(&cfg); err != nil {
		return err
	}

	applyDatabaseEnvFallback()

	return nil
}

// applyDatabaseEnvFallback fills in DB fields from env/k8s secret
// only when the YAML value was left empty/zero.
func applyDatabaseEnvFallback() {
	if cfg.Database.Host == "" {
		if v := os.Getenv("DB_HOST"); v != "" {
			cfg.Database.Host = v
		}
	}
	if cfg.Database.Port == 0 {
		if v := os.Getenv("DB_PORT"); v != "" {
			if p, err := strconv.Atoi(v); err == nil {
				cfg.Database.Port = p
			} else {
				logrus.Warnf("invalid DB_PORT value %q: %v", v, err)
			}
		}
	}
	if cfg.Database.User == "" {
		if v := os.Getenv("DB_USER"); v != "" {
			cfg.Database.User = v
		}
	}
	if cfg.Database.Password == "" {
		if v := os.Getenv("DB_PASSWORD"); v != "" {
			cfg.Database.Password = v
		}
	}
	if cfg.Database.Name == "" {
		if v := os.Getenv("DB_NAME"); v != "" {
			cfg.Database.Name = v
		}
	}
}

func Get() *Config {
	return &cfg
}

func (c *Config) DSN() string {
	return fmt.Sprintf(
		"host=%s port=%d user=%s password=%s dbname=%s sslmode=%s",
		c.Database.Host,
		c.Database.Port,
		c.Database.User,
		c.Database.Password,
		c.Database.Name,
		c.Database.SSLMode,
	)
}

func (c *Config) MigrationDSN() string {
	return fmt.Sprintf(
		"postgres://%s:%s@%s:%d/%s?sslmode=%s",
		c.Database.User,
		c.Database.Password,
		c.Database.Host,
		c.Database.Port,
		c.Database.Name,
		c.Database.SSLMode,
	)
}
