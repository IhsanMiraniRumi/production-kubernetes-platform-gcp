package repository

import (
	"context"

	"github.com/ihsanmiranirumi/devops-task/backend/domain"
	"gorm.io/gorm"
)

type repository struct {
	db *gorm.DB
}

func NewNameRepository(db *gorm.DB) domain.NameRepository {
	return &repository{
		db: db,
	}
}

func (r *repository) Create(
	ctx context.Context,
	tx *gorm.DB,
	name *domain.Name,
) (*domain.Name, error) {

	if tx == nil {
		tx = r.db
	}

	if err := tx.WithContext(ctx).Create(name).Error; err != nil {
		return nil, err
	}

	return name, nil
}

func (r *repository) GetAll(
	ctx context.Context,
) ([]domain.Name, error) {

	var names []domain.Name

	err := r.db.
		WithContext(ctx).
		Find(&names).Error

	return names, err
}

func (r *repository) GetByID(
	ctx context.Context,
	id uint,
) (*domain.Name, error) {

	var name domain.Name

	err := r.db.
		WithContext(ctx).
		First(&name, id).Error

	if err != nil {
		return nil, err
	}

	return &name, nil
}

func (r *repository) Update(
	ctx context.Context,
	tx *gorm.DB,
	name *domain.Name,
) (*domain.Name, error) {

	if tx == nil {
		tx = r.db
	}

	result := tx.
		WithContext(ctx).
		Model(&domain.Name{}).
		Where("id = ?", name.ID).
		Updates(name)

	if result.Error != nil {
		return nil, result.Error
	}

	if result.RowsAffected == 0 {
		return nil, gorm.ErrRecordNotFound
	}

	return r.GetByID(ctx, name.ID)
}

func (r *repository) Delete(
	ctx context.Context,
	tx *gorm.DB,
	id uint,
) error {

	if tx == nil {
		tx = r.db
	}

	return tx.
		WithContext(ctx).
		Delete(&domain.Name{}, id).
		Error
}
