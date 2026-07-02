package http

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/ihsanmiranirumi/devops-task/backend/health/usecase"
)

type Handler struct {
	usecase *usecase.HealthUsecase
}

func NewHandler(u *usecase.HealthUsecase) *Handler {
	return &Handler{
		usecase: u,
	}
}

func (h *Handler) Health(c *gin.Context) {

	if err := h.usecase.Check(); err != nil {

		c.JSON(http.StatusInternalServerError, gin.H{
			"status": "database unavailable",
		})

		return
	}

	c.JSON(http.StatusOK, gin.H{
		"status": "ok",
	})
}
