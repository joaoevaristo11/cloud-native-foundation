provider "aws"{
    profile = "default"
    region = "eu-north-1"
}

resource "aws_vpc" "myvpc"{
    cidr_block = "10.0.0.0/16"
    tags={
        Name = "cloud-native-vpc"
    }
}

resource "aws_subnet" "subnet_1"{
    vpc_id = aws_vpc.myvpc.id
    cidr_block = "10.0.1.0/24"
    availability_zone = "eu-north-1a"
    map_public_ip_on_launch = true # Para não pagarmos NAT Gateway


    tags={
        Name = "cloud-native-subnet-1"
    }
}

resource "aws_subnet" "subnet_2"{
    vpc_id = aws_vpc.myvpc.id
    cidr_block = "10.0.2.0/24"
    availability_zone = "eu-north-1b"
    map_public_ip_on_launch = true

    tags={
        Name = "cloud-native-subnet-2"
    }
}

resource "aws_internet_gateway" "gw"{
    vpc_id = aws_vpc.myvpc.id

    tags = {
        Name = "cloud-native-igw"
    }
}

resource "aws_route_table" "public_rt"{
    vpc_id = aws_vpc.myvpc.id

    route{
        cidr_block = "0.0.0.0/0" #Representa toda a internet
        gateway_id = aws_internet_gateway.gw.id
    }

    tags = {
        Name = "cloud-native-public-rt"
    }
}

resource "aws_route_table_association" "a"{
    subnet_id = aws_subnet.subnet_1.id
    route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "b" {
    subnet_id = aws_subnet.subnet_2.id
    route_table_id = aws_route_table.public_rt.id
}

