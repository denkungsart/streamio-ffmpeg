require 'spec_helper'

RSpec.describe 'FFmpeg child processes' do
  it 'passes PATH without application secrets to both ffprobe and ffmpeg' do
    previous = ENV['STREAMIO_TEST_SECRET']
    ENV['STREAMIO_TEST_SECRET'] = 'secret'

    %w[ffprobe ffmpeg].each do |name|
      path = File.join(tmp_path, name)
      File.write(path, <<~SH)
        #!/bin/sh
        printf '%s\\n' "$PATH" "$STREAMIO_TEST_SECRET" > "$0.env"
        exec #{name} "$@"
      SH
      File.chmod(0o755, path)
      allow(FFMPEG).to receive("#{name}_binary").and_return(path)
    end

    movie = FFMPEG::Movie.new("#{fixture_path}/movies/awesome movie.mov")
    movie.screenshot("#{tmp_path}/frame.jpg", seek_time: 1)

    %w[ffprobe ffmpeg].each do |name|
      expect(File.readlines("#{tmp_path}/#{name}.env").map(&:chomp)).to eq([ENV.fetch('PATH'), ''])
    end
  ensure
    ENV['STREAMIO_TEST_SECRET'] = previous
  end
end
