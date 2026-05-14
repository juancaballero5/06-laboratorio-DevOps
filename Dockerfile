FROM node:24-alpine AS build-frontend

WORKDIR /usr/app

COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci

COPY frontend/ .
RUN npm run build

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build-backend

WORKDIR /app

COPY backend/ .
RUN dotnet publish -c Release -o out

FROM mcr.microsoft.com/dotnet/sdk:8.0

WORKDIR /app

# Copia el binario publicado del backend
COPY --from=build-backend /app/out .

# Copia los estáticos de Astro al wwwroot que sirve .NET
COPY --from=build-frontend /usr/app/dist ./wwwroot

EXPOSE 3000

CMD ["dotnet", "MangaApi.dll"]