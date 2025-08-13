use tch::{Cuda};

fn main() {
    let cuda_available = Cuda::is_available();
    if cuda_available {
        println!("CUDA is available!");
    } else {
        println!("CUDA is not available.");
    }
    if Cuda::cudnn_is_available() {
        println!("cuDNN is available!");
    } else {
        println!("cuDNN is not available.");
    }
}
