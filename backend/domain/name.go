package domain

import (
	"context"
	"time"

	"gorm.io/gorm"
)

type Name struct {
	ID uint `gorm:"primaryKey" json:"id"`

	Name string `gorm:"size:255;not null" json:"name"`

	CreatedAt time.Time      `json:"created_at"`
	UpdatedAt time.Time      `json:"updated_at"`
	DeletedAt gorm.DeletedAt `gorm:"index" json:"-"`
}

type CreateNameRequest struct {
	Name string `json:"name" binding:"required"`
}

type UpdateNameRequest struct {
	Name string `json:"name" binding:"required"`
}

type NameRepository interface {
	Create(ctx context.Context, tx *gorm.DB, name *Name) (*Name, error)
	GetAll(ctx context.Context) ([]Name, error)
	GetByID(ctx context.Context, id uint) (*Name, error)
	Update(ctx context.Context, tx *gorm.DB, name *Name) (*Name, error)
	Delete(ctx context.Context, tx *gorm.DB, id uint) error
}

type NameUsecase interface {
	Create(ctx context.Context, req CreateNameRequest) (*Name, error)
	GetAll(ctx context.Context) ([]Name, error)
	GetByID(ctx context.Context, id uint) (*Name, error)
	Update(ctx context.Context, id uint, req UpdateNameRequest) (*Name, error)
	Delete(ctx context.Context, id uint) error
}
