$pdflatex = "xelatex -file-line-error -halt-on-error -interaction=nonstopmode -synctex=1 %O %S";
$xelatex = "xelatex -file-line-error -halt-on-error -interaction=nonstopmode -no-pdf -synctex=1 %O %S";
$xdvipdfmx="xdvipdfmx -E -o %D %O %S";

$pdf_mode = 1;
$dvi_mode = 0;
$postscript_mode = 0;

$bibtex_use = 1.5;

$go_mode = 1;

# 在 OneDrive 之外完成多轮编译。不同项目分别使用自己的本机缓存。
use Cwd ();
use File::Spec ();
use Digest::MD5 ();
use File::Copy ();
use File::Compare ();
if ($^O eq 'darwin' && $ENV{TMPDIR} && -f 'main.tex') {
    $out_dir = File::Spec->catdir($ENV{TMPDIR}, 'chdthesis-' . Digest::MD5::md5_hex(Cwd::getcwd()));
    mkdir $out_dir, 0700 unless -d $out_dir;
    # 首轮也让 latexmk 从缓存中读取 .bbl，以免误用根目录的旧 .aux。
    if (-f 'main.bbl' && ! -e "$out_dir/main.bbl") {
        File::Copy::copy('main.bbl', "$out_dir/main.bbl") or die "Cannot seed main.bbl: $!";
    }
}

# 编译成功后才更新 PDF、SyncTeX 和编辑器使用的索引。
$success_cmd = 'internal finish_thesis %R %W';
sub finish_thesis {
    my ($name, $dir) = @_;
    return 0 unless $name eq 'main' && -f 'main.tex';
    if ($dir =~ m{/chdthesis-[a-f0-9]{32}\z}) {
        for my $ext (qw(aux bbl lof lot out toc synctex.gz pdf)) {
            my $file = "main.$ext";
            next unless -s "$dir/$file";
            die "Refusing to overwrite symlink: $file" if -l $file;
            next if -f $file && File::Compare::compare("$dir/$file", $file) == 0;
            File::Copy::copy("$dir/$file", $file) or die "Cannot update $file: $!";
        }
    }
    return 0 unless -s 'main.pdf';
    # 只清理编号副本，包括 main.aux 6.aux 2.aux 这样的嵌套副本。
    opendir(my $dh, '.') or return 0;
    while (my $file = readdir $dh) {
        next unless $file =~ /\Amain\.(aux|bbl|lof|lot|out|toc|synctex\(busy\))(?: [1-9][0-9]*\.\1)+\z/;
        next if -l $file || ! -f $file;
        unlink $file or warn "Cannot remove $file: $!\n";
    }
    closedir $dh;
    return 0;
}

$clean_ext = 'glo gls hd loa synctex.gz xdv';

$makeindex = 'makeindex -s gind.ist %O -o %D %S';
add_cus_dep('glo', 'gls', 0, 'makegls');
sub makegls {
    system("makeindex -s gglo.ist -o \"$_[0].gls\" \"$_[0].glo\"");
}
