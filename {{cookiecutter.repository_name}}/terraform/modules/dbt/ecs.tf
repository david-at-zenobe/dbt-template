resource "aws_ecs_cluster" "dbt" {
  name = var.project_name
}

resource "aws_cloudwatch_log_group" "dbt" {
  name              = "/ecs/${var.project_name}"
  retention_in_days = 30
}

resource "aws_ecs_task_definition" "dbt" {
  family                   = var.project_name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.ecs_cpu
  memory                   = var.ecs_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name      = "dbt"
      image     = "${aws_ecr_repository.dbt.repository_url}:latest"
      essential = true

      environment = [
        { name = "GLUE_ROLE_ARN", value = aws_iam_role.ecs_task.arn },
        { name = "AWS_REGION", value = var.aws_region },
        { name = "GLUE_DATABASE", value = var.glue_database },
        { name = "S3_DATA_LOCATION", value = "s3://${var.s3_data_bucket}/" },
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.dbt.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "dbt"
        }
      }
    }
  ])
}

resource "aws_security_group" "dbt_task" {
  name   = "${var.project_name}-ecs-task"
  vpc_id = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
