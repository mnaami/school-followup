package org.schoolfollowup;

import org.springframework.boot.SpringApplication;

public class TestSchoolFollowupApplication {

	public static void main(String[] args) {
		SpringApplication.from(SchoolFollowupApplication::main).with(TestcontainersConfiguration.class).run(args);
	}

}
