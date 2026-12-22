from pydantic import BaseModel, EmailStr, Field


class RegisterIn(BaseModel):
    name: str = Field(min_length=1, max_length=255)
    email: EmailStr
    password: str = Field(min_length=6, max_length=128)


class LoginIn(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class PriceCompareIn(BaseModel):
    seller_price: float = Field(gt=0)
    min_price: float = Field(ge=0)
    max_price: float = Field(ge=0)


class PriceUpdateIn(BaseModel):
    min_price: float = Field(gt=0)
    max_price: float = Field(gt=0)
    condition_label: str = Field(default="new", min_length=1, max_length=50)
    source: str | None = Field(default=None, max_length=255)
