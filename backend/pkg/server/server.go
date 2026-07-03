package server

import (
	"context"
	"fmt"

	"github.com/gin-gonic/gin"
	"github.com/sirupsen/logrus"

	"github.com/ihsanmiranirumi/devops-task/backend/pkg/config"
	"github.com/ihsanmiranirumi/devops-task/backend/pkg/database"

	// Health
	healthHTTP "github.com/ihsanmiranirumi/devops-task/backend/health/delivery/http"
	healthRepo "github.com/ihsanmiranirumi/devops-task/backend/health/repository"
	healthUC "github.com/ihsanmiranirumi/devops-task/backend/health/usecase"

	// Name
	nameHTTP "github.com/ihsanmiranirumi/devops-task/backend/name/delivery/http"
	nameRepo "github.com/ihsanmiranirumi/devops-task/backend/name/repository"
	nameUC "github.com/ihsanmiranirumi/devops-task/backend/name/usecase"

	"github.com/gin-contrib/cors"
)

func Run(ctx context.Context) error {
	_ = ctx // keep for future use

	cfg := config.Get()

	gin.SetMode(cfg.Server.Mode)

	// Database
	db, err := database.NewPostgres(cfg)
	if err != nil {
		return err
	}

	healthRepository := healthRepo.NewHealthRepository(db)
	healthUsecase := healthUC.NewHealthUsecase(healthRepository)
	healthHandler := healthHTTP.NewHandler(healthUsecase)

	nameRepository := nameRepo.NewNameRepository(db)
	nameUsecase := nameUC.NewNameUsecase(nameRepository)
	nameHandler := nameHTTP.NewHandler(nameUsecase)

	router := gin.New()

	router.Use(
		cors.New(cors.Config{
			AllowOrigins: []string{
				"http://localhost:3000",
			},
			AllowMethods: []string{
				"GET",
				"POST",
				"PUT",
				"DELETE",
				"OPTIONS",
			},
			AllowHeaders: []string{
				"Origin",
				"Content-Type",
				"Authorization",
			},
		}),
		gin.Logger(),
		gin.Recovery(),
	)

	// Root endpoint
	router.GET("/", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"message": "Application is running",
		})
	})

	if err := router.SetTrustedProxies(nil); err != nil {
		return err
	}

	api := router.Group("") // e.g. /api/v1

	healthHTTP.RegisterRoutes(api, healthHandler)
	nameHTTP.RegisterRoutes(api, nameHandler)

	logrus.Infof("HTTP server started on :%d", cfg.Server.Port)

	return router.Run(fmt.Sprintf(":%d", cfg.Server.Port))
}
