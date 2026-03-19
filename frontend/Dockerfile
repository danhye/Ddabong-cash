# Flutter web multi-stage build
# 1) 빌드: Flutter SDK 이미지에서 웹 빌드
FROM cirrusci/flutter:stable AS builder
WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build web --release

# 2) 런타임: nginx로 서빙, 포트 3000으로 노출
FROM nginx:stable-alpine
COPY --from=builder /app/build/web /usr/share/nginx/html
RUN sed -i '' 's/listen       80;/listen       3000;/' /etc/nginx/conf.d/default.conf
EXPOSE 3000
CMD ["nginx", "-g", "daemon off;"]
