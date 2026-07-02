package usecase

import "github.com/ihsanmiranirumi/devops-task/backend/health/repository"

type HealthUsecase struct {
	repo repository.HealthRepository
}

func NewHealthUsecase(r repository.HealthRepository) *HealthUsecase {
	return &HealthUsecase{
		repo: r,
	}
}

func (u *HealthUsecase) Check() error {
	return u.repo.Ping()
}
