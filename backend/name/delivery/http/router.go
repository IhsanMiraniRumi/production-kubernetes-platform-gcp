package http

import "github.com/gin-gonic/gin"

func RegisterRoutes(r *gin.RouterGroup, handler *Handler) {

	r.POST("/names", handler.Create)
	r.GET("/names", handler.GetAll)
	r.GET("/names/:id", handler.GetByID)
	r.PUT("/names/:id", handler.Update)
	r.DELETE("/names/:id", handler.Delete)

}
