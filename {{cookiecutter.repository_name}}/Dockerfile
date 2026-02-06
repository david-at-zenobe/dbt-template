FROM python:3.10-slim

WORKDIR /dbt

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY dbt_project.yml profiles.yml packages.yml ./
COPY models/ models/
COPY seeds/ seeds/
COPY macros/ macros/
COPY snapshots/ snapshots/
COPY analyses/ analyses/

RUN dbt deps

ENTRYPOINT ["dbt"]
CMD ["run", "--target", "prod"]
