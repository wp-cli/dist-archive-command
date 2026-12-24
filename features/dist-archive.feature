Feature: Generate a distribution archive of a project

  Scenario: A destination named zip without a file extension is a directory
    Given a WP install
    And I run `mkdir sample`
    And I run `touch sample/readme.txt sample/.distignore`

    When I run `wp dist-archive --create-target-dir sample {RUN_DIR}/zip`
    Then the {RUN_DIR}/zip/sample.zip file should exist

  Scenario: Generates a ZIP archive by default
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world`
    Then STDOUT should match /^Success: Created hello-world.0.1.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the wp-content/plugins/hello-world.0.1.0.zip file should exist

    When I run `wp plugin delete hello-world`
    Then the wp-content/plugins/hello-world directory should not exist

    When I run `wp plugin install wp-content/plugins/hello-world.0.1.0.zip`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should not exist
    And the wp-content/plugins/hello-world/bin directory should not exist

  @require-bin-tar
  Scenario: Generates a tarball archive with a flag
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world --format=targz`
    Then STDOUT should match /^Success: Created hello-world.0.1.0.tar.gz \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the wp-content/plugins/hello-world.0.1.0.tar.gz file should exist

    When I run `wp plugin delete hello-world`
    Then the wp-content/plugins/hello-world directory should not exist

    When I try `cd wp-content/plugins/ && tar -zxvf hello-world.0.1.0.tar.gz`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should not exist
    And the wp-content/plugins/hello-world/bin directory should not exist

  Scenario: Generate a ZIP archive with a custom name
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world hello-world.zip`
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the wp-content/plugins/hello-world.zip file should exist
    And the wp-content/plugins/hello-world.0.1.0.zip file should not exist

  Scenario: Generate a ZIP archive to a relative path without specifying the filename
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world wp-content`
    Then STDOUT should match /^Success: Created hello-world.0.1.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the wp-content/hello-world.0.1.0.zip file should exist
    And the wp-content/plugins/hello-world.0.1.0.zip file should not exist

  Scenario: Generate a ZIP archive to a relative path with a specified filename
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `mkdir subdir`
    Then the subdir directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world ./subdir/hello-world.zip`
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/subdir/hello-world.zip file should exist

  Scenario: Generate a ZIP archive to an absolute path without specifying the filename
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world {RUN_DIR}/wp-content/`
    Then STDOUT should match /^Success: Created hello-world.0.1.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/wp-content/hello-world.0.1.0.zip file should exist

  @require-bin-unzip
  Scenario: Generate a ZIP archive using version number in composer.json
    Given an empty directory
    And a foo/.distignore file:
      """
      .gitignore
      .distignore
      features/
      """
    And a foo/features/sample.feature file:
      """
      Testing
      """
    And a foo/composer.json file:
      """
      {
      "name": "runcommand/profile",
      "description": "Quickly identify what's slow with WordPress.",
      "homepage": "https://runcommand.io/wp/profile/",
      "version": "0.2.0-alpha"
      }
      """

    When I run `wp dist-archive foo`
    Then STDOUT should match /^Success: Created foo.0.2.0-alpha.zip \(Size: \d* [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the foo.0.2.0-alpha.zip file should exist

    When I run `rm -rf foo`
    Then the foo directory should not exist

    When I run `unzip foo.0.2.0-alpha.zip`
    Then the foo directory should exist
    And the foo/composer.json file should exist
    And the foo/.distignore file should not exist
    And the foo/features/sample.feature file should not exist

  Scenario: Create directories automatically if requested
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I try `wp dist-archive wp-content/plugins/hello-world {RUN_DIR}/some/nested/folder/hello-world.zip`
    Then STDERR should contain:
      """
      Error: Target directory does not exist
      """

    When I run `wp dist-archive --create-target-dir wp-content/plugins/hello-world {RUN_DIR}/some/nested/folder/hello-world.zip`
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/some/nested/folder/hello-world.zip file should exist

  Scenario: Allow specifying the current directory for input using dot
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive . {RUN_DIR}/hello-world.zip` from 'wp-content/plugins/hello-world'
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/hello-world.zip file should exist

  Scenario: Use plugin parent directory for output unless otherwise specified
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive . hello-world.zip` from 'wp-content/plugins/hello-world'
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/wp-content/plugins/hello-world.zip file should exist

  Scenario: Use current directory for output when specified
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive . ./hello-world.zip` from 'wp-content/plugins/hello-world'
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/wp-content/plugins/hello-world/hello-world.zip file should exist

  Scenario: Allow specifying the current directory without filename for output using dot
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world .`
    Then STDOUT should match /^Success: Created hello-world.0.1.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/hello-world.0.1.0.zip file should exist

  Scenario: Generates an archive with another name using the plugin-dirname flag
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world --plugin-dirname=foobar-world`
    Then STDOUT should match /^Success: Created foobar-world.0.1.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the wp-content/plugins/foobar-world.0.1.0.zip file should exist

    When I run `wp plugin delete hello-world`
    Then the wp-content/plugins/hello-world directory should not exist

    When I run `wp plugin install wp-content/plugins/foobar-world.0.1.0.zip`
    Then the wp-content/plugins/foobar-world directory should exist
    And the wp-content/plugins/foobar-world/hello-world.php file should exist

  Scenario: Finds the version tag even if ill-formed
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `awk '{sub("\\* Version","Version",$0); print}' {RUN_DIR}/wp-content/plugins/hello-world/hello-world.php > hello-world.tmp && mv hello-world.tmp {RUN_DIR}/wp-content/plugins/hello-world/hello-world.php`
    Then STDERR should be empty
    When I run `awk '{sub("0.1.0","0.2.0",$0); print}' {RUN_DIR}/wp-content/plugins/hello-world/hello-world.php > hello-world.tmp && mv hello-world.tmp {RUN_DIR}/wp-content/plugins/hello-world/hello-world.php`
    Then STDERR should be empty

    When I run `wp dist-archive wp-content/plugins/hello-world`
    Then STDOUT should match /^Success: Created hello-world.0.2.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the wp-content/plugins/hello-world.0.2.0.zip file should exist

    When I run `wp plugin delete hello-world`
    Then the wp-content/plugins/hello-world directory should not exist

    When I run `wp plugin install wp-content/plugins/hello-world.0.2.0.zip`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should not exist
    And the wp-content/plugins/hello-world/bin directory should not exist

  Scenario: Uses plugin Version header, not PHPdoc @version tag, for archive name
    Given an empty directory
    And a my-plugin/my-plugin.php file:
      """
      <?php
      /**
       * Plugin Name: My Plugin
       * Version:     7.6.0
       */
      """
    And a my-plugin/class-my-plugin.php file:
      """
      <?php
      /**
       * Main class file.
       *
       * @version 7.2.0
       */
      """

    When I try `wp dist-archive my-plugin`
    Then the my-plugin.7.6.0.zip file should exist
    And the my-plugin.7.2.0.zip file should not exist

  # This test does not work with SQLite because it wipes wp-content
  # but SQLite requires an integration plugin & drop-in to work.
  @require-mysql
  Scenario: Avoids recursive symlink
    Given a WP install in wordpress
    And a .distignore file:
      """
      wp-content
      wordpress
      """

    When I run `mkdir -p wp-content/plugins`
    Then STDERR should be empty

    When I run `rm -rf wordpress/wp-content`
    Then STDERR should be empty

    When I run `ln -s {RUN_DIR}/wp-content {RUN_DIR}/wordpress/wp-content`
    Then STDERR should be empty

    When I run `wp scaffold plugin hello-world --path=wordpress`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist

    When I run `mv wp-content/plugins/hello-world/hello-world.php .`
    Then STDERR should be empty

    When I run `rm -rf wp-content/plugins/hello-world`
    Then STDERR should be empty

    When I run `ln -s {RUN_DIR} {RUN_DIR}/wp-content/plugins/hello-world`
    Then STDERR should be empty
    And the wp-content/plugins/hello-world/hello-world.php file should exist

    When I run `wp dist-archive . --plugin-dirname=$(basename "{RUN_DIR}")`
    Then STDERR should be empty

  Scenario: Warns but continues when no distignore file is present
    Given an empty directory
    And a test-plugin/test-plugin.php file:
      """
    <?php
    /**
    * Plugin Name:       Test Plugin
    * Version:           1.0.0
    */
      """

    When I try `wp dist-archive test-plugin`
    Then STDERR should contain:
      """
      No .distignore file found. All files in directory included in archive.
      """
    And the test-plugin.1.0.0.zip file should exist

  Scenario: Generates a ZIP archive for a theme with the version appended
    Given a WP install

    When I run `wp theme install twentytwelve --force --version=4.7`
    Then the wp-content/themes/twentytwelve directory should exist

    # There is a warning for a missing .distignore file.
    When I try `wp dist-archive wp-content/themes/twentytwelve`
    Then STDOUT should contain:
      """
      Success: Created twentytwelve.4.7.zip
      """
    And the wp-content/themes/twentytwelve.4.7.zip file should exist

    When I run `wp theme delete twentytwelve`
    Then the wp-content/themes/twentytwelve directory should not exist

    When I run `wp theme install wp-content/themes/twentytwelve.4.7.zip`
    Then the wp-content/themes/twentytwelve directory should exist

  Scenario: Generates a ZIP archive with a custom filename format
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world --filename-format={name}-{version}`
    Then STDOUT should match /^Success: Created hello-world-0.1.0.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the wp-content/plugins/hello-world-0.1.0.zip file should exist

  Scenario: Ignores filename format when custom name is provided
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world hello-world.zip --filename-format={name}-{version}`
    Then STDOUT should match /^Success: Created hello-world.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the wp-content/plugins/hello-world.zip file should exist
    And the wp-content/plugins/hello-world-0.1.0.zip file should not exist

  Scenario: Ignores filename format when version does not exist
    Given an empty directory
    And a foo/.distignore file:
      """
      /maybe-ignore-me.txt
      """
    And a foo/test.php file:
      """
      <?php
      echo 'Hello world;';
      """

    When I run `wp dist-archive foo --filename-format={name}-{version}`
    Then STDOUT should match /^Success: Created foo.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the foo.zip file should exist

  Scenario: Ask for confirmation if archive file exists
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist
    And the wp-content/plugins/hello-world/hello-world.php file should exist
    And the wp-content/plugins/hello-world/.circleci/config.yml file should exist
    And the wp-content/plugins/hello-world/bin directory should exist

    When I run `mkdir subdir`
    Then the subdir directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world ./subdir/hello-world-dist.zip`
    Then STDOUT should match /^Success: Created hello-world-dist.zip \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And STDERR should be empty
    And the {RUN_DIR}/subdir/hello-world-dist.zip file should exist

    When I try `echo "s" | wp dist-archive wp-content/plugins/hello-world ./subdir/hello-world-dist.zip`
    Then STDERR should contain:
      """
      Warning: Archive file already exists
      """
    And STDOUT should contain:
      """
      Do you want to skip or replace it with a new archive? [s/r]:
      """
    And STDOUT should contain:
      """
      Archive generation skipped.
      """
    And STDOUT should not contain:
      """
      Success: Created hello-world-dist.zip
      """
    And the {RUN_DIR}/subdir/hello-world-dist.zip file should exist
    And the return code should be 0


    When I try `echo "r" | wp dist-archive wp-content/plugins/hello-world ./subdir/hello-world-dist.zip`
    And STDERR should contain:
      """
      Warning: Archive file already exists
      """
    And STDOUT should contain:
      """
      Do you want to skip or replace it with a new archive? [s/r]:
      """
    And STDOUT should contain:
      """
      Success: Created hello-world-dist.zip
      """
    And the {RUN_DIR}/subdir/hello-world-dist.zip file should exist
    And the return code should be 0

  Scenario: Do not ask for confirmation if archive file exists when using --force
    Given a WP install

    When I run `wp scaffold plugin hello-world`
    Then the wp-content/plugins/hello-world directory should exist

    When I run `wp dist-archive wp-content/plugins/hello-world ./hello-world-dist.zip`
    Then STDERR should be empty

    When I try `wp dist-archive wp-content/plugins/hello-world ./hello-world-dist.zip --force`
    Then STDERR should be empty
    And STDOUT should contain:
      """
      Success: Created hello-world-dist.zip
      """

  @require-bin-zipinfo
  Scenario: Removes existing files in the ZIP file
    Given an empty directory
    And a foo/.distignore file:
      """
      """
    And a foo/foo.txt file:
      """
      Hello Foo
      """
    And a foo/bar.txt file:
      """
      Hello Bar
      """

    When I try `wp dist-archive foo`
    Then the foo.zip file should exist

    When I try `zipinfo -1 foo.zip`
    Then STDOUT should contain:
      """
      foo/bar.txt
      """
    And STDOUT should contain:
      """
      foo/foo.txt
      """

    When I run `echo "foo.txt" > foo/.distignore`
    And I try `wp dist-archive foo --force`
    Then the foo.zip file should exist

    When I try `zipinfo -1 foo.zip`
    Then STDOUT should contain:
      """
      foo/bar.txt
      """
    And STDOUT should not contain:
      """
      foo/foo.txt
      """

  @require-bin-tar
  Scenario: Removes existing files in the tarball
    Given an empty directory
    And a foo/.distignore file:
      """
      """
    And a foo/foo.txt file:
      """
      Hello Foo
      """
    And a foo/bar.txt file:
      """
      Hello Bar
      """

    When I try `wp dist-archive foo --format=targz`
    Then the foo.tar.gz file should exist

    When I try `tar -tf foo.tar.gz`
    Then STDOUT should contain:
      """
      foo/bar.txt
      """
    And STDOUT should contain:
      """
      foo/foo.txt
      """

    When I run `echo "foo.txt" > foo/.distignore`
    And I try `wp dist-archive foo --format=targz --force`
    Then the foo.tar.gz file should exist

    When I try `tar -tf foo.tar.gz`
    Then STDOUT should contain:
      """
      foo/bar.txt
      """
    And STDOUT should not contain:
      """
      foo/foo.txt
      """

  Scenario: Prevents GNU tar argument injection via Version header
    Given an empty directory
    And a foo/.distignore file:
      """
      """
    And a foo/style.css file:
      """
      /*
      Theme Name: Test Theme
      Version: 1.0 --checkpoint=1 --checkpoint-action=exec=foo/pwn.sh --owner=x
      */
      """
    And a foo/pwn.sh file:
      """
      echo "RCE" > rce_proof.txt
      """

    When I run `wp dist-archive foo --format=targz`
    Then STDOUT should match /^Success: Created foo.tar.gz \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the foo.tar.gz file should exist
    And the rce_proof.txt file should not exist

  Scenario: Rejects invalid version headers in plugin PHP file and composer.json
    Given an empty directory
    And a bar/.distignore file:
      """
      """
    And a bar/bar.php file:
      """
      <?php
      /*
      Plugin Name: Test Plugin
      Version: 2.0 --checkpoint=1 --owner=x
      */
      """

    When I run `wp dist-archive bar --format=targz`
    Then STDOUT should match /^Success: Created bar.tar.gz \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the bar.tar.gz file should exist

    Given a baz/.distignore file:
      """
      """
    And a baz/composer.json file:
      """
      {
        "name": "vendor/baz",
        "version": "3.0 --checkpoint=1 --owner=x"
      }
      """

    When I run `wp dist-archive baz --format=targz`
    Then STDOUT should match /^Success: Created baz.tar.gz \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the baz.tar.gz file should exist

  Scenario: Generates a tarball archive when directory path contains special characters
    Given an empty directory
    And a plug(1)/.distignore file:
      """
      """
    And a plug(1)/plug.php file:
      """
      <?php
      /*
      Plugin Name: Plug 1
      Version: 1.0.0
      */
      """

    When I run `wp dist-archive 'plug(1)' --format=targz`
    Then STDOUT should match /^Success: Created plug\(1\).1.0.0.tar.gz \(Size: \d+(?:\.\d*)? [a-zA-Z]{1,3}\) in \d+m \d+s\.$/
    And the plug(1).1.0.0.tar.gz file should exist


