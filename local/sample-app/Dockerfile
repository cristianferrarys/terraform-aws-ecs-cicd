# Minimal HTTP app on port 8000 (the container_port default) to smoke-test ECS on Floci.
FROM python:3.12-alpine
WORKDIR /app
RUN echo "<h1>Hello from ECS on Floci</h1>" > index.html
EXPOSE 8000
CMD ["python", "-m", "http.server", "8000"]
