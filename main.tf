resource "aws_instance" "example" {
  ami           = "ami-0a0081a88111d4715"
  instance_type = "t3.micro"

  tags = {
    Name = "HelloWorld"
  }
}
