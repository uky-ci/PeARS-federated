FROM docker.io/library/python:3.12-slim

WORKDIR /app

RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y poppler-utils && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install requirements and additionally install Gunicorn
COPY requirements.txt /app
RUN pip install --upgrade pip && \
    pip install --requirement requirements.txt && \
    pip install gunicorn

ENV SQLALCHEMY_DATABASE_URI="sqlite:////var/lib/pears/data/app.db"
ENV LOGO_PATH="/var/lib/pears/data"
ENV PODS_DIR="/var/lib/pears/data/pods"
ENV SUGGESTIONS_DIR="/var/lib/pears/data/userdata"
ENV CAPTCHA_DIR="/var/lib/pears/data/.captchas"
ENV MAINTENANCE_MODE_FILE="/var/lib/pears/data/.maintenance_mode"

COPY . /app

# Set the entrypoint script to be executed
RUN chmod +x /app/deployment/entrypoint.sh && \
    chmod +x /app/deployment/install-lang.py && \
    ln -s /dev/stdout system.log
CMD ["/app/deployment/entrypoint.sh"]

# Make port 80 available to the world outside this container
EXPOSE 80
