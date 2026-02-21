<?php
/**
 * Plugin Name: Hello World
 * Description: A simple sample plugin
 * Version: 1.0.0
 * Author: Your Name
 */

function hello_world_shortcode() {
    return '<h1>Hello, World!</h1>';
}
add_shortcode('hello_world', 'hello_world_shortcode');
