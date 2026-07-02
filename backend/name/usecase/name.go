package usecase

import (
	"context"

	"github.com/ihsanmiranirumi/devops-task/backend/domain"
)

type nameUsecase struct {
	repo domain.NameRepository
}

func NewNameUsecase(repo domain.NameRepository) domain.NameUsecase {
	return &nameUsecase{
		repo: repo,
	}
}

func (u *nameUsecase) Create(
	ctx context.Context,
	req domain.CreateNameRequest,
) (*domain.Name, error) {

	name := &domain.Name{
		Name: req.Name,
	}

	return u.repo.Create(ctx, nil, name)
}

func (u *nameUsecase) GetAll(
	ctx context.Context,
) ([]domain.Name, error) {

	return u.repo.GetAll(ctx)
}

func (u *nameUsecase) GetByID(
	ctx context.Context,
	id uint,
) (*domain.Name, error) {

	return u.repo.GetByID(ctx, id)
}

func (u *nameUsecase) Update(
	ctx context.Context,
	id uint,
	req domain.UpdateNameRequest,
) (*domain.Name, error) {

	name := &domain.Name{
		ID:   id,
		Name: req.Name,
	}

	return u.repo.Update(ctx, nil, name)
}

func (u *nameUsecase) Delete(
	ctx context.Context,
	id uint,
) error {

	return u.repo.Delete(ctx, nil, id)
}
